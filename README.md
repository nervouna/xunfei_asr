# xunfei_asr

A Dart/Flutter SDK for iFLYTEK LFASR (录音文件转写) APIs.

一个用于讯飞 LFASR（录音文件转写）接口的 Dart/Flutter SDK。

## Features / 功能

- Upload local audio files to LFASR (`uploadFile`) / 上传本地音频文件。
- Upload by external URL (`uploadUrl`) / 通过外链 URL 上传音频。
- Query recognition results (`getResult`) / 查询转写状态与结果。
- Poll until completion (`waitForResult`) / 轮询直到任务结束。
- Parse LFASR result JSON into structured sentences (`ResultParser`) / 将结果解析为结构化句子。
- Typed exceptions for clear error handling / 提供结构化异常便于错误处理。

## Getting Started / 快速开始

### Prerequisites / 前置条件

- A valid iFLYTEK Open Platform app with LFASR enabled.
- You need `appId` and `secretKey` from the platform.

- 需要在讯飞开放平台注册并开通 LFASR 服务。
- 需要获取对应的 `appId` 与 `secretKey`。

Official docs / 官方文档:

- https://www.xfyun.cn/doc/asr/ifasr/API.html

### Installation / 安装

Add dependency in `pubspec.yaml`:

```yaml
dependencies:
	xunfei_asr: ^0.0.1
```

Then run:

```bash
dart pub get
```

## Usage / 用法

### Basic flow / 基本流程

```dart
import 'package:xunfei_asr/xunfei_asr.dart';

Future<void> transcribeDemo() async {
	final client = LfasrClient(
		appId: 'your-app-id',
		secretKey: 'your-secret-key',
	);

	try {
		final upload = await client.uploadFile('path/to/audio.wav');

		final result = await client.waitForResult(
			upload.orderId,
			interval: const Duration(seconds: 2),
			maxAttempts: 120,
		);

		if (result.orderResult != null) {
			final sentences = ResultParser.parse(result.orderResult!);
			final text = ResultParser.toPlainText(sentences);
			print(text);
		}
	} on LfasrNetworkException catch (e) {
		print('Network error: [${e.code}] ${e.message}');
	} on LfasrTimeoutException catch (e) {
		print('Timeout: [${e.code}] ${e.message}');
	} on LfasrTaskFailedException catch (e) {
		print('Task failed (failType=${e.failType}): ${e.message}');
	} on LfasrException catch (e) {
		print('LFASR error: [${e.code}] ${e.message}');
	} finally {
		client.close();
	}
}
```

### Upload by URL / URL 上传

```dart
final upload = await client.uploadUrl(
	audioUrl: 'https://example.com/audio.wav',
	fileName: 'audio.wav',
	fileSize: 1024 * 1024,
);
```

For a runnable example, see `example/main.dart`.

完整可运行示例见 `example/main.dart`。

## Error Handling / 错误处理

- `LfasrNetworkException`: network or HTTP errors / 网络或 HTTP 异常。
- `LfasrParseException`: invalid response payload / 响应解析失败。
- `LfasrTimeoutException`: polling timeout / 轮询超时。
- `LfasrTaskFailedException`: LFASR task failed / 转写任务失败。
- `LfasrException`: other LFASR business errors / 其他业务异常。

## Notes / 说明

- This package is an unofficial community SDK and is not affiliated with iFLYTEK.
- 本项目为社区实现，与讯飞官方无隶属关系。

## Contributing / 贡献

Issues and pull requests are welcome:

- https://github.com/nervouna/xunfei_asr/issues
