// 讯飞 LFASR SDK 异常类型定义

/// SDK 基础异常
class LfasrException implements Exception {
  final String code;
  final String message;

  LfasrException({required this.code, required this.message});

  @override
  String toString() => 'LfasrException(code: $code, message: $message)';
}

/// 网络异常（超时、HTTP 错误）
class LfasrNetworkException extends LfasrException {
  final int? httpStatusCode;

  LfasrNetworkException({
    required super.code,
    required super.message,
    this.httpStatusCode,
  });

  @override
  String toString() =>
      'LfasrNetworkException(code: $code, message: $message, httpStatusCode: $httpStatusCode)';
}

/// JSON 解析异常
class LfasrParseException extends LfasrException {
  final String? rawResponse;

  LfasrParseException({
    required super.code,
    required super.message,
    this.rawResponse,
  });

  @override
  String toString() =>
      'LfasrParseException(code: $code, message: $message, rawResponse: $rawResponse)';
}

/// 转写失败异常
class LfasrTaskFailedException extends LfasrException {
  final int failType;

  LfasrTaskFailedException({
    required super.code,
    required super.message,
    required this.failType,
  });

  @override
  String toString() =>
      'LfasrTaskFailedException(code: $code, message: $message, failType: $failType)';
}

/// 轮询超时异常
class LfasrTimeoutException extends LfasrException {
  LfasrTimeoutException({required super.code, required super.message});

  @override
  String toString() => 'LfasrTimeoutException(code: $code, message: $message)';
}
