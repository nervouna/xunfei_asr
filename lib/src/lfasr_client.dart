import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'exceptions.dart';
import 'models/get_result_response.dart';
import 'models/order_status.dart';
import 'models/upload_options.dart';
import 'models/upload_response.dart';
import 'signer.dart';

/// 讯飞 LFASR SDK 核心客户端
class LfasrClient {
  final String _appId;
  final String _secretKey;
  final http.Client _httpClient;
  final bool _ownsHttpClient;

  /// 构造函数
  ///
  /// [appId] 讯飞开放平台 appId
  /// [secretKey] 讯飞开放平台 secretKey
  /// [httpClient] 可选的自定义 HTTP 客户端
  LfasrClient({
    required String appId,
    required String secretKey,
    http.Client? httpClient,
  }) : _appId = appId,
       _secretKey = secretKey,
       _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null {
    if (appId.isEmpty) {
      throw ArgumentError.value(appId, 'appId', 'appId must not be empty');
    }
    if (secretKey.isEmpty) {
      throw ArgumentError.value(
        secretKey,
        'secretKey',
        'secretKey must not be empty',
      );
    }
  }

  /// 处理 HTTP 响应
  ///
  /// 检查状态码、解析 JSON、校验业务 code。
  /// 返回响应中的 content 字段。
  dynamic _processResponse(http.Response response) {
    // 非 200 状态码抛出网络异常
    if (response.statusCode != 200) {
      throw LfasrNetworkException(
        code: 'NETWORK_ERROR',
        message: 'HTTP error: ${response.statusCode}',
        httpStatusCode: response.statusCode,
      );
    }

    // 尝试解析 JSON
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw LfasrParseException(
        code: 'PARSE_ERROR',
        message: 'Invalid JSON response',
        rawResponse: response.body,
      );
    }

    // 校验业务 code
    final code = json['code'] as String?;
    if (code != '000000') {
      throw LfasrException(
        code: code ?? 'UNKNOWN',
        message: (json['descInfo'] as String?) ?? 'Unknown error',
      );
    }

    return json['content'];
  }

  /// 构建鉴权查询参数
  ///
  /// 返回包含 appId、ts、signa 的 Map。
  Map<String, String> _buildAuthParams() {
    final ts = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final signa = Signer.generateSigna(
      appId: _appId,
      secretKey: _secretKey,
      ts: ts,
    );
    return {'appId': _appId, 'ts': ts, 'signa': signa};
  }

  /// 上传本地音频文件
  ///
  /// [filePath] 音频文件路径
  /// [options] 可选上传参数
  Future<UploadResponse> uploadFile(
    String filePath, {
    UploadOptions? options,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('File not found', filePath);
    }

    final bytes = await file.readAsBytes();
    final fileName = filePath.split(Platform.pathSeparator).last;
    final fileSize = bytes.length;

    final params = _buildAuthParams();
    params['fileName'] = fileName;
    params['fileSize'] = fileSize.toString();
    params['duration'] = '200';

    if (options != null) {
      params.addAll(options.toQueryParameters());
    }

    final uri = Uri.parse(
      'https://raasr.xfyun.cn/v2/api/upload',
    ).replace(queryParameters: params);

    final http.Response response;
    try {
      response = await _httpClient.post(
        uri,
        body: bytes,
        headers: {'Content-Type': 'application/octet-stream'},
      );
    } on SocketException catch (e) {
      throw LfasrNetworkException(
        code: 'NETWORK_ERROR',
        message: 'Network error: ${e.message}',
      );
    }

    final content = _processResponse(response);
    return UploadResponse.fromJson(content as Map<String, dynamic>);
  }

  /// 通过 URL 外链上传音频
  ///
  /// [audioUrl] 音频文件 URL
  /// [fileName] 文件名
  /// [fileSize] 文件大小（字节）
  /// [options] 可选上传参数
  Future<UploadResponse> uploadUrl({
    required String audioUrl,
    required String fileName,
    required int fileSize,
    UploadOptions? options,
  }) async {
    if (audioUrl.isEmpty) {
      throw ArgumentError.value(
        audioUrl,
        'audioUrl',
        'audioUrl must not be empty',
      );
    }

    final params = _buildAuthParams();
    params['fileName'] = fileName;
    params['fileSize'] = fileSize.toString();
    params['audioMode'] = 'urlLink';
    params['audioUrl'] = audioUrl;

    if (options != null) {
      params.addAll(options.toQueryParameters());
    }

    final uri = Uri.parse(
      'https://raasr.xfyun.cn/v2/api/upload',
    ).replace(queryParameters: params);

    final http.Response response;
    try {
      response = await _httpClient.post(uri);
    } on SocketException catch (e) {
      throw LfasrNetworkException(
        code: 'NETWORK_ERROR',
        message: 'Network error: ${e.message}',
      );
    }

    final content = _processResponse(response);
    return UploadResponse.fromJson(content as Map<String, dynamic>);
  }

  /// 查询转写结果
  ///
  /// [orderId] 订单号
  /// [resultType] 查询类型，默认 transfer
  Future<GetResultResponse> getResult(
    String orderId, {
    String resultType = 'transfer',
  }) async {
    final params = _buildAuthParams();
    params['orderId'] = orderId;
    params['resultType'] = resultType;

    final uri = Uri.parse(
      'https://raasr.xfyun.cn/v2/api/getResult',
    ).replace(queryParameters: params);

    final http.Response response;
    try {
      response = await _httpClient.get(uri);
    } on SocketException catch (e) {
      throw LfasrNetworkException(
        code: 'NETWORK_ERROR',
        message: 'Network error: ${e.message}',
      );
    }

    final content = _processResponse(response);
    return GetResultResponse.fromJson(content as Map<String, dynamic>);
  }

  /// 轮询等待转写完成
  ///
  /// [orderId] 订单号
  /// [interval] 轮询间隔，默认 5 秒
  /// [maxAttempts] 最大轮询次数，默认 60
  /// [onStatusChange] 状态变化回调
  Future<GetResultResponse> waitForResult(
    String orderId, {
    Duration interval = const Duration(seconds: 5),
    int maxAttempts = 60,
    void Function(OrderStatus status)? onStatusChange,
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final result = await getResult(orderId);
      final status = result.orderInfo.status;

      onStatusChange?.call(status);

      if (status == OrderStatus.completed) {
        return result;
      }

      if (status == OrderStatus.failed) {
        throw LfasrTaskFailedException(
          code: 'TASK_FAILED',
          message: 'Task failed with failType: ${result.orderInfo.failType}',
          failType: result.orderInfo.failType ?? 0,
        );
      }

      await Future.delayed(interval);
    }

    throw LfasrTimeoutException(
      code: 'TIMEOUT',
      message:
          'Polling timed out after $maxAttempts attempts for order: $orderId',
    );
  }

  /// 释放资源
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }
}
