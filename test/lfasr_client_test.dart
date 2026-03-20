import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('LfasrClient constructor', () {
    test('creates instance with valid appId and secretKey', () {
      final client = LfasrClient(appId: 'myAppId', secretKey: 'mySecret');
      // Should not throw
      expect(client, isA<LfasrClient>());
      client.close();
    });

    test('throws ArgumentError when appId is empty', () {
      expect(
        () => LfasrClient(appId: '', secretKey: 'mySecret'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when secretKey is empty', () {
      expect(
        () => LfasrClient(appId: 'myAppId', secretKey: ''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when both appId and secretKey are empty', () {
      expect(
        () => LfasrClient(appId: '', secretKey: ''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('accepts a custom httpClient', () {
      final customClient = http.Client();
      final client = LfasrClient(
        appId: 'myAppId',
        secretKey: 'mySecret',
        httpClient: customClient,
      );
      expect(client, isA<LfasrClient>());
      client.close();
      // customClient should still be usable since LfasrClient doesn't own it
      customClient.close();
    });
  });

  group('LfasrClient.close()', () {
    test('can be called without error on default client', () {
      final client = LfasrClient(appId: 'myAppId', secretKey: 'mySecret');
      // Should not throw
      client.close();
    });

    test('can be called without error with custom httpClient', () {
      final customClient = http.Client();
      final client = LfasrClient(
        appId: 'myAppId',
        secretKey: 'mySecret',
        httpClient: customClient,
      );
      // Should not throw — does not close the injected client
      client.close();
      customClient.close();
    });
  });

  group('LfasrClient.getResult()', () {
    String makeGetResultResponse(
      int status, {
      int failType = 0,
      String? orderResult,
    }) {
      final content = <String, dynamic>{
        'orderInfo': {
          'orderId': 'order-abc',
          'status': status,
          'failType': failType,
        },
      };
      if (orderResult != null) {
        content['orderResult'] = orderResult;
      }
      return jsonEncode({
        'code': '000000',
        'descInfo': 'success',
        'content': content,
      });
    }

    test(
      'sends GET request to correct URL with orderId and resultType',
      () async {
        late Uri capturedUri;
        late String capturedMethod;

        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          capturedMethod = request.method;
          return http.Response(
            makeGetResultResponse(4, orderResult: '{}'),
            200,
          );
        });

        final client = LfasrClient(
          appId: 'testApp',
          secretKey: 'testKey',
          httpClient: mockClient,
        );

        await client.getResult('order-abc', resultType: 'translate');

        expect(capturedMethod, equals('GET'));
        expect(capturedUri.host, equals('raasr.xfyun.cn'));
        expect(capturedUri.path, equals('/v2/api/getResult'));
        expect(capturedUri.queryParameters['orderId'], equals('order-abc'));
        expect(capturedUri.queryParameters['resultType'], equals('translate'));
        expect(capturedUri.queryParameters['appId'], equals('testApp'));
        expect(capturedUri.queryParameters.containsKey('ts'), isTrue);
        expect(capturedUri.queryParameters.containsKey('signa'), isTrue);
        client.close();
      },
    );

    test('status 0 (created) returns response with created status', () async {
      final mockClient = MockClient((request) async {
        return http.Response(makeGetResultResponse(0), 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final result = await client.getResult('order-abc');

      expect(result.orderInfo.status, equals(OrderStatus.created));
      expect(result.orderInfo.orderId, equals('order-abc'));
      expect(result.orderResult, isNull);
      client.close();
    });

    test(
      'status 3 (processing) returns response with processing status',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response(makeGetResultResponse(3), 200);
        });

        final client = LfasrClient(
          appId: 'testApp',
          secretKey: 'testKey',
          httpClient: mockClient,
        );

        final result = await client.getResult('order-abc');

        expect(result.orderInfo.status, equals(OrderStatus.processing));
        expect(result.orderResult, isNull);
        client.close();
      },
    );

    test('status 4 (completed) returns response with orderResult', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          makeGetResultResponse(4, orderResult: '{"lattice":[]}'),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final result = await client.getResult('order-abc');

      expect(result.orderInfo.status, equals(OrderStatus.completed));
      expect(result.orderResult, equals('{"lattice":[]}'));
      client.close();
    });

    test('status -1 (failed) returns response with failType', () async {
      final mockClient = MockClient((request) async {
        return http.Response(makeGetResultResponse(-1, failType: 3), 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final result = await client.getResult('order-abc');

      expect(result.orderInfo.status, equals(OrderStatus.failed));
      expect(result.orderInfo.failType, equals(3));
      client.close();
    });

    test('throws LfasrException when code is not "000000"', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'code': '26601', 'descInfo': 'invalid order id'}),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.getResult('bad-order'),
        throwsA(
          isA<LfasrException>()
              .having((e) => e.code, 'code', equals('26601'))
              .having((e) => e.message, 'message', equals('invalid order id')),
        ),
      );
      client.close();
    });

    test('throws LfasrParseException when response is invalid JSON', () async {
      final mockClient = MockClient((request) async {
        return http.Response('not valid json {{{', 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.getResult('order-abc'),
        throwsA(isA<LfasrParseException>()),
      );
      client.close();
    });

    test('throws LfasrNetworkException on SocketException', () async {
      final mockClient = MockClient((request) async {
        throw const SocketException('connection reset');
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.getResult('order-abc'),
        throwsA(isA<LfasrNetworkException>()),
      );
      client.close();
    });

    test('throws LfasrNetworkException for non-200 HTTP status', () async {
      final mockClient = MockClient((request) async {
        return http.Response('internal error', 503);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.getResult('order-abc'),
        throwsA(
          isA<LfasrNetworkException>().having(
            (e) => e.httpStatusCode,
            'httpStatusCode',
            equals(503),
          ),
        ),
      );
      client.close();
    });
  });

  group('LfasrClient.waitForResult()', () {
    String makeResponse(int status, {int failType = 0, String? orderResult}) {
      final content = <String, dynamic>{
        'orderInfo': {
          'orderId': 'order-123',
          'status': status,
          'failType': failType,
        },
      };
      if (orderResult != null) {
        content['orderResult'] = orderResult;
      }
      return jsonEncode({
        'code': '000000',
        'descInfo': 'success',
        'content': content,
      });
    }

    test('returns result when status is completed on first poll', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          makeResponse(4, orderResult: '{"lattice":[]}'),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final result = await client.waitForResult(
        'order-123',
        interval: Duration.zero,
      );

      expect(result.orderInfo.status, equals(OrderStatus.completed));
      expect(result.orderResult, equals('{"lattice":[]}'));
      client.close();
    });

    test('polls until completed after processing statuses', () async {
      var callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        if (callCount < 3) {
          return http.Response(makeResponse(3), 200);
        }
        return http.Response(
          makeResponse(4, orderResult: '{"lattice":[]}'),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final result = await client.waitForResult(
        'order-123',
        interval: Duration.zero,
      );

      expect(callCount, equals(3));
      expect(result.orderInfo.status, equals(OrderStatus.completed));
      client.close();
    });

    test('throws LfasrTaskFailedException when status is failed', () async {
      final mockClient = MockClient((request) async {
        return http.Response(makeResponse(-1, failType: 2), 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.waitForResult('order-123', interval: Duration.zero),
        throwsA(
          isA<LfasrTaskFailedException>().having(
            (e) => e.failType,
            'failType',
            equals(2),
          ),
        ),
      );
      client.close();
    });

    test('throws LfasrTimeoutException when maxAttempts exceeded', () async {
      final mockClient = MockClient((request) async {
        return http.Response(makeResponse(3), 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      expect(
        () => client.waitForResult(
          'order-123',
          interval: Duration.zero,
          maxAttempts: 3,
        ),
        throwsA(isA<LfasrTimeoutException>()),
      );
      client.close();
    });

    test('calls onStatusChange callback on each poll', () async {
      var callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        if (callCount == 1) return http.Response(makeResponse(0), 200);
        if (callCount == 2) return http.Response(makeResponse(3), 200);
        return http.Response(
          makeResponse(4, orderResult: '{"lattice":[]}'),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final statuses = <OrderStatus>[];
      await client.waitForResult(
        'order-123',
        interval: Duration.zero,
        onStatusChange: (status) => statuses.add(status),
      );

      expect(statuses, [
        OrderStatus.created,
        OrderStatus.processing,
        OrderStatus.completed,
      ]);
      client.close();
    });

    test('calls onStatusChange even when task fails', () async {
      final mockClient = MockClient((request) async {
        return http.Response(makeResponse(-1, failType: 1), 200);
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final statuses = <OrderStatus>[];
      try {
        await client.waitForResult(
          'order-123',
          interval: Duration.zero,
          onStatusChange: (status) => statuses.add(status),
        );
      } on LfasrTaskFailedException {
        // expected
      }

      expect(statuses, [OrderStatus.failed]);
      client.close();
    });

    test('waits roughly one interval between polling attempts', () async {
      var callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        if (callCount == 1) {
          return http.Response(makeResponse(3), 200);
        }
        return http.Response(
          makeResponse(4, orderResult: '{"lattice":[]}'),
          200,
        );
      });

      final client = LfasrClient(
        appId: 'testApp',
        secretKey: 'testKey',
        httpClient: mockClient,
      );

      final watch = Stopwatch()..start();
      await client.waitForResult(
        'order-123',
        interval: const Duration(milliseconds: 40),
        maxAttempts: 2,
      );
      watch.stop();

      expect(callCount, 2);
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(30));
      client.close();
    });
  });
}
