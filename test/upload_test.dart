import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

const _successJson = '''
{
  "code": "000000",
  "descInfo": "success",
  "content": {
    "orderId": "test-order-123",
    "taskEstimateTime": 60
  }
}
''';

void main() {
  group('uploadFile', () {
    test(
      'uploads file bytes with correct Content-Type and returns UploadResponse',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('upload_test_');
        final tempFile = File('${tempDir.path}/test_audio.wav');
        final fileBytes = [0x01, 0x02, 0x03, 0x04, 0x05];
        tempFile.writeAsBytesSync(fileBytes);

        try {
          late http.Request capturedRequest;

          final mockClient = MockClient((request) async {
            capturedRequest = request;
            return http.Response(_successJson, 200);
          });

          final client = LfasrClient(
            appId: 'testAppId',
            secretKey: 'testSecret',
            httpClient: mockClient,
          );

          final result = await client.uploadFile(tempFile.path);

          // Verify request body is the file bytes
          expect(capturedRequest.bodyBytes, equals(fileBytes));

          // Verify Content-Type is application/octet-stream
          expect(
            capturedRequest.headers['content-type'],
            contains('application/octet-stream'),
          );

          // Verify it's a POST request
          expect(capturedRequest.method, equals('POST'));

          // Verify query params contain required fields
          final uri = capturedRequest.url;
          expect(uri.queryParameters['appId'], equals('testAppId'));
          expect(uri.queryParameters['fileName'], equals('test_audio.wav'));
          expect(uri.queryParameters['fileSize'], equals('5'));
          expect(uri.queryParameters.containsKey('ts'), isTrue);
          expect(uri.queryParameters.containsKey('signa'), isTrue);

          // Verify response
          expect(result, isA<UploadResponse>());
          expect(result.orderId, equals('test-order-123'));
          expect(result.taskEstimateTime, equals(60));

          client.close();
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      },
    );

    test('throws FileSystemException when file does not exist', () async {
      final mockClient = MockClient((request) async {
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      expect(
        () => client.uploadFile('/non/existent/path/audio.wav'),
        throwsA(isA<FileSystemException>()),
      );

      client.close();
    });

    test(
      'successful upload returns UploadResponse with correct fields',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('upload_test2_');
        final tempFile = File('${tempDir.path}/sample.mp3');
        tempFile.writeAsBytesSync([0xAA, 0xBB, 0xCC]);

        try {
          final mockClient = MockClient((request) async {
            return http.Response(_successJson, 200);
          });

          final client = LfasrClient(
            appId: 'myApp',
            secretKey: 'myKey',
            httpClient: mockClient,
          );

          final result = await client.uploadFile(tempFile.path);

          expect(result.orderId, equals('test-order-123'));
          expect(result.taskEstimateTime, equals(60));

          client.close();
        } finally {
          tempDir.deleteSync(recursive: true);
        }
      },
    );

    test('throws LfasrNetworkException on SocketException', () async {
      final tempDir = Directory.systemTemp.createTempSync('upload_network_');
      final tempFile = File('${tempDir.path}/sample.wav');
      tempFile.writeAsBytesSync([0x10, 0x20]);

      try {
        final mockClient = MockClient((request) async {
          throw const SocketException('network down');
        });

        final client = LfasrClient(
          appId: 'myApp',
          secretKey: 'myKey',
          httpClient: mockClient,
        );

        expect(
          () => client.uploadFile(tempFile.path),
          throwsA(isA<LfasrNetworkException>()),
        );

        client.close();
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });

  group('uploadUrl', () {
    test('sends POST with empty body', () async {
      late http.Request capturedRequest;

      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      await client.uploadUrl(
        audioUrl: 'https://example.com/audio.wav',
        fileName: 'audio.wav',
        fileSize: 1024,
      );

      // Verify POST with empty body
      expect(capturedRequest.method, equals('POST'));
      expect(capturedRequest.bodyBytes, isEmpty);

      client.close();
    });

    test('includes audioUrl in query params', () async {
      late Uri capturedUri;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      await client.uploadUrl(
        audioUrl: 'https://example.com/audio.wav',
        fileName: 'audio.wav',
        fileSize: 1024,
      );

      expect(
        capturedUri.queryParameters['audioUrl'],
        equals('https://example.com/audio.wav'),
      );

      client.close();
    });

    test('includes audioMode as urlLink in query params', () async {
      late Uri capturedUri;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      await client.uploadUrl(
        audioUrl: 'https://example.com/audio.wav',
        fileName: 'audio.wav',
        fileSize: 1024,
      );

      expect(capturedUri.queryParameters['audioMode'], equals('urlLink'));

      client.close();
    });

    test('throws ArgumentError when audioUrl is empty', () {
      final mockClient = MockClient((request) async {
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      expect(
        () => client.uploadUrl(
          audioUrl: '',
          fileName: 'audio.wav',
          fileSize: 1024,
        ),
        throwsA(isA<ArgumentError>()),
      );

      client.close();
    });

    test('successful upload returns UploadResponse', () async {
      final mockClient = MockClient((request) async {
        return http.Response(_successJson, 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      final result = await client.uploadUrl(
        audioUrl: 'https://example.com/audio.wav',
        fileName: 'audio.wav',
        fileSize: 2048,
      );

      expect(result, isA<UploadResponse>());
      expect(result.orderId, equals('test-order-123'));
      expect(result.taskEstimateTime, equals(60));

      client.close();
    });

    test('throws LfasrNetworkException on SocketException', () async {
      final mockClient = MockClient((request) async {
        throw const SocketException('network down');
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecret',
        httpClient: mockClient,
      );

      expect(
        () => client.uploadUrl(
          audioUrl: 'https://example.com/audio.wav',
          fileName: 'audio.wav',
          fileSize: 2048,
        ),
        throwsA(isA<LfasrNetworkException>()),
      );

      client.close();
    });
  });
}
