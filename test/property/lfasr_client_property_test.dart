/// **Feature: xunfei-lfasr-sdk**
///
/// Property-based tests for LfasrClient error handling and response parsing.
library;

import 'dart:convert';

import 'package:glados/glados.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

/// Generator for random [UploadOptions] with various combinations of optional parameters.
extension UploadOptionsAny on Any {
  Generator<UploadOptions> get uploadOptions => combine8(
    letterOrDigits.nullable, // language
    letterOrDigits.nullable, // callbackUrl
    letterOrDigits.nullable, // hotWord
    positiveInt.nullable, // roleType
    positiveInt.nullable, // roleNum
    letterOrDigits.nullable, // pd
    letterOrDigits.nullable, // audioMode
    letterOrDigits.nullable, // resultType
    (l, c, h, rt, rn, p, am, rest) => UploadOptions(
      language: l,
      callbackUrl: c,
      hotWord: h,
      roleType: rt,
      roleNum: rn,
      pd: p,
      audioMode: am,
      resultType: rest,
    ),
  );
}

/// Generator for non-"000000" error code strings.
/// Uses map to guarantee the generated code is never "000000".
extension ErrorCodeAny on Any {
  Generator<String> get errorCode => any.nonEmptyLetterOrDigits.map(
    (code) => code == '000000' ? '${code}x' : code,
  );
}

/// Generator for [OrderStatus] — pick from valid enum values only.
extension OrderStatusClientAny on Any {
  Generator<OrderStatus> get orderStatus => choose(OrderStatus.values.toList());
}

/// Generator for [OrderInfo] with all fields.
extension OrderInfoClientAny on Any {
  Generator<OrderInfo> get orderInfo => combine5(
    nonEmptyLetterOrDigits, // orderId
    orderStatus, // status
    positiveIntOrZero.nullable, // failType
    positiveIntOrZero.nullable, // originalDuration
    positiveIntOrZero.nullable, // realDuration
    (String id, OrderStatus s, int? ft, int? od, int? rd) => OrderInfo(
      orderId: id,
      status: s,
      failType: ft,
      originalDuration: od,
      realDuration: rd,
    ),
  );
}

/// Generator for [GetResultResponse] with orderInfo and optional orderResult.
extension GetResultResponseClientAny on Any {
  Generator<GetResultResponse> get getResultResponse => combine2(
    orderInfo,
    nonEmptyLetterOrDigits.nullable, // orderResult (nullable string)
    (OrderInfo info, String? result) =>
        GetResultResponse(orderInfo: info, orderResult: result),
  );
}

void main() {
  /// **Feature: xunfei-lfasr-sdk, Property 2: API 错误响应处理**
  ///
  /// **Validates: Requirements 3.3, 5.5**
  group('Property 2: API 错误响应处理', () {
    Glados2<String, String>(
      any.errorCode,
      any.nonEmptyLetterOrDigits,
      ExploreConfig(numRuns: 100),
    ).test(
      'API error response throws LfasrException with matching code and message',
      (String errorCode, String descInfo) async {
        // Build a mock HTTP client that returns an error API response
        final mockClient = MockClient((request) async {
          final body = jsonEncode({'code': errorCode, 'descInfo': descInfo});
          return http.Response(body, 200);
        });

        final client = LfasrClient(
          appId: 'testAppId',
          secretKey: 'testSecretKey',
          httpClient: mockClient,
        );

        try {
          await client.getResult('test-order-id');
          fail('Expected LfasrException to be thrown');
        } on LfasrException catch (e) {
          expect(e.code, equals(errorCode));
          expect(e.message, equals(descInfo));
        } finally {
          client.close();
        }
      },
    );
  });

  /// **Feature: xunfei-lfasr-sdk, Property 9: HTTP 错误状态码传递**
  ///
  /// **Validates: Requirements 9.3**
  ///
  /// For ANY non-200 HTTP status code, the client should throw
  /// LfasrNetworkException with the exception's httpStatusCode field
  /// equal to that status code.
  group('Property 9: HTTP 错误状态码传递', () {
    // Generate non-200 status codes: map [100, 598] so that values >= 200
    // are shifted by +1, producing [100..199, 201..599] and skipping 200.
    Glados<int>(
      any.intInRange(100, 598).map((v) => v >= 200 ? v + 1 : v),
      ExploreConfig(numRuns: 100),
    ).test(
      'Non-200 HTTP status code throws LfasrNetworkException with matching httpStatusCode',
      (int statusCode) async {
        final mockClient = MockClient((request) async {
          return http.Response('error', statusCode);
        });

        final client = LfasrClient(
          appId: 'testAppId',
          secretKey: 'testSecretKey',
          httpClient: mockClient,
        );

        try {
          await client.getResult('test-order-id');
          fail('Expected LfasrNetworkException to be thrown');
        } on LfasrNetworkException catch (e) {
          expect(e.httpStatusCode, equals(statusCode));
        } finally {
          client.close();
        }
      },
    );
  });

  /// **Feature: xunfei-lfasr-sdk, Property 8: 成功响应解析正确性**
  ///
  /// **Validates: Requirements 3.2, 5.2**
  ///
  /// For ANY code "000000" valid API JSON response, the client's parsed
  /// response object fields should match the corresponding fields in the
  /// original JSON.
  group('Property 8: 成功响应解析正确性', () {
    Glados<GetResultResponse>(
      any.getResultResponse,
      ExploreConfig(numRuns: 100),
    ).test('Successful response fields match original JSON content', (
      GetResultResponse generated,
    ) async {
      // Build the content JSON matching what the API would return
      final contentJson = generated.toJson();

      // Build the full API response with code "000000"
      final apiResponse = {
        'code': '000000',
        'descInfo': 'success',
        'content': contentJson,
      };

      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode(apiResponse), 200);
      });

      final client = LfasrClient(
        appId: 'testAppId',
        secretKey: 'testSecretKey',
        httpClient: mockClient,
      );

      try {
        final result = await client.getResult('test-order-id');

        // Verify all OrderInfo fields match
        expect(result.orderInfo.orderId, equals(generated.orderInfo.orderId));
        expect(result.orderInfo.status, equals(generated.orderInfo.status));
        expect(result.orderInfo.failType, equals(generated.orderInfo.failType));
        expect(
          result.orderInfo.originalDuration,
          equals(generated.orderInfo.originalDuration),
        );
        expect(
          result.orderInfo.realDuration,
          equals(generated.orderInfo.realDuration),
        );

        // Verify orderResult matches
        expect(result.orderResult, equals(generated.orderResult));
      } finally {
        client.close();
      }
    });
  });

  /// **Feature: xunfei-lfasr-sdk, Property 3: 查询参数构造完整性**
  ///
  /// **Validates: Requirements 3.4, 3.7, 4.2**
  ///
  /// For ANY upload request parameter combination (including required appId,
  /// ts, signa, fileName, fileSize and optional language, callbackUrl, hotWord,
  /// roleType, roleNum, pd, audioMode, audioUrl etc.), the constructed request
  /// URL query string should contain all non-null parameters, and each
  /// parameter's value should match the input.
  group('Property 3: 查询参数构造完整性', () {
    Glados3<UploadOptions, String, int>(
      any.uploadOptions,
      any.nonEmptyLetterOrDigits, // audioUrl
      any.positiveInt, // fileSize
      ExploreConfig(numRuns: 100),
    ).test(
      'uploadUrl request URL contains all expected parameters with correct values',
      (UploadOptions options, String audioUrl, int fileSize) async {
        final fileName = 'test_audio.wav';
        Map<String, String>? capturedQueryParams;

        final mockClient = MockClient((request) async {
          capturedQueryParams = request.url.queryParameters;
          final body = jsonEncode({
            'code': '000000',
            'descInfo': 'success',
            'content': {'orderId': 'mock-order-id', 'taskEstimateTime': 60},
          });
          return http.Response(body, 200);
        });

        final client = LfasrClient(
          appId: 'testAppId',
          secretKey: 'testSecretKey',
          httpClient: mockClient,
        );

        try {
          await client.uploadUrl(
            audioUrl: audioUrl,
            fileName: fileName,
            fileSize: fileSize,
            options: options,
          );

          // Verify captured query parameters exist
          expect(capturedQueryParams, isNotNull);
          final params = capturedQueryParams!;

          // Verify required auth params are present
          expect(params, contains('appId'));
          expect(params['appId'], equals('testAppId'));
          expect(params, contains('ts'));
          expect(params, contains('signa'));

          // Verify required upload params
          expect(params['fileName'], equals(fileName));
          expect(params['fileSize'], equals(fileSize.toString()));
          expect(params['audioUrl'], equals(audioUrl));

          // audioMode: uploadUrl sets 'urlLink' first, then options may override
          final expectedAudioMode = options.audioMode ?? 'urlLink';
          expect(params['audioMode'], equals(expectedAudioMode));

          // Verify each non-null optional field is present with correct value
          if (options.language != null) {
            expect(params['language'], equals(options.language));
          }
          if (options.callbackUrl != null) {
            expect(params['callbackUrl'], equals(options.callbackUrl));
          }
          if (options.hotWord != null) {
            expect(params['hotWord'], equals(options.hotWord));
          }
          if (options.roleType != null) {
            expect(params['roleType'], equals(options.roleType.toString()));
          }
          if (options.roleNum != null) {
            expect(params['roleNum'], equals(options.roleNum.toString()));
          }
          if (options.pd != null) {
            expect(params['pd'], equals(options.pd));
          }
          if (options.resultType != null) {
            expect(params['resultType'], equals(options.resultType));
          }
        } finally {
          client.close();
        }
      },
    );
  });

  /// **Feature: xunfei-lfasr-sdk, Property 10: 轮询回调调用次数**
  ///
  /// **Validates: Requirements 7.6**
  ///
  /// For ANY polling sequence (consisting of n query responses, the last
  /// being a terminal state), the status change callback function should
  /// be called exactly n times (where n = total number of responses).
  group('Property 10: 轮询回调调用次数', () {
    Glados2<int, bool>(
      any.intInRange(0, 11), // n: number of processing responses (0-10)
      any.choose([
        true,
        false,
      ]), // terminalIsCompleted: true=completed, false=failed
      ExploreConfig(numRuns: 100),
    ).test(
      'Callback is called exactly n+1 times for n processing + 1 terminal response',
      (int n, bool terminalIsCompleted) async {
        var callCount = 0;
        var callbackCount = 0;

        // Build a mock that returns processing for the first n calls,
        // then a terminal response on the (n+1)th call.
        final mockClient = MockClient((request) async {
          final current = callCount++;
          final OrderStatus status;
          if (current < n) {
            status = OrderStatus.processing;
          } else {
            status = terminalIsCompleted
                ? OrderStatus.completed
                : OrderStatus.failed;
          }

          final content = <String, dynamic>{
            'orderInfo': {
              'orderId': 'test-order',
              'status': status.value,
              if (status == OrderStatus.failed) 'failType': 1,
            },
          };

          final body = jsonEncode({
            'code': '000000',
            'descInfo': 'success',
            'content': content,
          });
          return http.Response(body, 200);
        });

        final client = LfasrClient(
          appId: 'testAppId',
          secretKey: 'testSecretKey',
          httpClient: mockClient,
        );

        try {
          await client.waitForResult(
            'test-order',
            interval: Duration.zero,
            maxAttempts: n + 2, // enough room for all responses
            onStatusChange: (status) {
              callbackCount++;
            },
          );
        } on LfasrTaskFailedException {
          // Expected when terminal state is failed — ignore
        } finally {
          client.close();
        }

        // Total responses = n processing + 1 terminal = n + 1
        expect(callbackCount, equals(n + 1));
      },
    );
  });
}
