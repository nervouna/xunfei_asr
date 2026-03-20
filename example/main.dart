import 'dart:io';

import 'package:xunfei_asr/xunfei_asr.dart';

/// 讯飞录音文件转写 SDK 使用示例
///
/// 使用前请将音频文件放到 `assets/` 目录下（默认使用 `assets/demo.wav`）。
///
/// 运行方式：
/// ```bash
/// dart run example/main.dart
/// ```
///
/// 程序会提示你输入 appId 和 secretKey，然后上传 demo 文件并轮询等待转写结果。
void main() async {
  stdout.write('请输入 appId: ');
  final appId = stdin.readLineSync()?.trim() ?? '';

  stdout.write('请输入 secretKey: ');
  final secretKey = stdin.readLineSync()?.trim() ?? '';

  if (appId.isEmpty || secretKey.isEmpty) {
    stderr.writeln('appId 和 secretKey 不能为空');
    exit(1);
  }

  const filePath = 'example/assets/demo-audio.wav';
  if (!File(filePath).existsSync()) {
    stderr.writeln('请先将音频文件放到 $filePath');
    exit(1);
  }

  final client = LfasrClient(appId: appId, secretKey: secretKey);

  try {
    // 方式一：上传本地文件
    stdout.writeln('正在上传...');
    final uploadResult = await client.uploadFile(filePath);
    stdout.writeln('上传成功，orderId: ${uploadResult.orderId}');

    // 轮询等待转写完成（可根据音频时长调整 interval 与 maxAttempts）
    stdout.writeln('等待转写完成...');
    final result = await client.waitForResult(
      uploadResult.orderId,
      interval: const Duration(seconds: 2),
      maxAttempts: 120,
      onStatusChange: (status) => stdout.writeln('当前状态: $status'),
    );

    // 解析并输出结果
    final orderResult = result.orderResult;
    if (orderResult == null) {
      stderr.writeln('转写结果为空');
      exit(1);
    }

    final sentences = ResultParser.parse(orderResult);
    final text = ResultParser.toPlainText(sentences);

    stdout.writeln('\n===== 转写结果 =====');
    stdout.writeln(text);
  } on LfasrNetworkException catch (e) {
    stderr.writeln('网络异常: [${e.code}] ${e.message}');
    if (e.httpStatusCode != null) {
      stderr.writeln('HTTP 状态码: ${e.httpStatusCode}');
    }
    stderr.writeln('可尝试方式二：使用音频外链上传（uploadUrl）。');
  } on LfasrTimeoutException catch (e) {
    stderr.writeln('轮询超时: [${e.code}] ${e.message}');
    stderr.writeln('建议增大 maxAttempts 或 interval 后重试。');
  } on LfasrTaskFailedException catch (e) {
    stderr.writeln('任务失败: [${e.code}] ${e.message}');
    stderr.writeln('failType: ${e.failType}');
  } on LfasrException catch (e) {
    stderr.writeln('转写失败: [${e.code}] ${e.message}');
    exit(1);
  } finally {
    client.close();
  }
}

/// 方式二：通过外链 URL 上传音频（演示用，默认不调用）
Future<void> uploadByUrlExample({
  required LfasrClient client,
  required String audioUrl,
  required String fileName,
  required int fileSize,
}) async {
  final uploadResult = await client.uploadUrl(
    audioUrl: audioUrl,
    fileName: fileName,
    fileSize: fileSize,
  );

  final result = await client.waitForResult(uploadResult.orderId);
  final orderResult = result.orderResult;
  if (orderResult == null) return;

  final text = ResultParser.toPlainText(ResultParser.parse(orderResult));
  stdout.writeln('URL 上传转写结果: $text');
}
