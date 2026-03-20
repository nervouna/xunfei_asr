import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('公共 API 导出验证', () {
    test('LfasrClient 可通过 barrel export 访问', () {
      // Verify LfasrClient is accessible and constructible
      expect(
        () => LfasrClient(appId: 'test', secretKey: 'test'),
        returnsNormally,
      );
    });

    test('Signer 可通过 barrel export 访问', () {
      final signa = Signer.generateSigna(
        appId: 'testApp',
        secretKey: 'testKey',
        ts: '1234567890',
      );
      expect(signa, isA<String>());
      expect(signa.isNotEmpty, isTrue);
    });

    test('ResultParser 可通过 barrel export 访问', () {
      expect(ResultParser.toPlainText([]), equals(''));
    });

    test('UploadResponse 可通过 barrel export 访问', () {
      final response = UploadResponse(orderId: 'o1', taskEstimateTime: 30);
      expect(response.orderId, equals('o1'));
      expect(response.taskEstimateTime, equals(30));

      final json = response.toJson();
      final restored = UploadResponse.fromJson(json);
      expect(restored, equals(response));
    });

    test('GetResultResponse 可通过 barrel export 访问', () {
      final response = GetResultResponse(
        orderInfo: OrderInfo(orderId: 'o1', status: OrderStatus.completed),
        orderResult: null,
      );
      expect(response.orderInfo.orderId, equals('o1'));
    });

    test('OrderInfo 可通过 barrel export 访问', () {
      final info = OrderInfo(orderId: 'o1', status: OrderStatus.created);
      expect(info.orderId, equals('o1'));
      expect(info.status, equals(OrderStatus.created));
    });

    test('OrderStatus 枚举可通过 barrel export 访问', () {
      expect(OrderStatus.created.value, equals(0));
      expect(OrderStatus.processing.value, equals(3));
      expect(OrderStatus.completed.value, equals(4));
      expect(OrderStatus.failed.value, equals(-1));
      expect(OrderStatus.fromValue(4), equals(OrderStatus.completed));
    });

    test('Sentence 和 Word 可通过 barrel export 访问', () {
      final word = Word(text: '你好', property: WordProperty.normal);
      final sentence = Sentence(beginTime: 0, endTime: 1000, words: [word]);
      expect(sentence.text, equals('你好'));
      expect(sentence.words.first.text, equals('你好'));
    });

    test('WordProperty 枚举可通过 barrel export 访问', () {
      expect(WordProperty.normal.value, equals('n'));
      expect(WordProperty.smooth.value, equals('s'));
      expect(WordProperty.punctuation.value, equals('p'));
      expect(WordProperty.segment.value, equals('g'));
      expect(WordProperty.fromValue('n'), equals(WordProperty.normal));
    });

    test('UploadOptions 可通过 barrel export 访问', () {
      const options = UploadOptions(language: 'cn', roleType: 1);
      final params = options.toQueryParameters();
      expect(params['language'], equals('cn'));
      expect(params['roleType'], equals('1'));
    });

    test('异常类型可通过 barrel export 访问', () {
      expect(
        LfasrException(code: 'E1', message: 'test'),
        isA<LfasrException>(),
      );
      expect(
        LfasrNetworkException(code: 'E2', message: 'net', httpStatusCode: 500),
        isA<LfasrNetworkException>(),
      );
      expect(
        LfasrParseException(code: 'E3', message: 'parse', rawResponse: '{}'),
        isA<LfasrParseException>(),
      );
      expect(
        LfasrTaskFailedException(code: 'E4', message: 'fail', failType: 1),
        isA<LfasrTaskFailedException>(),
      );
      expect(
        LfasrTimeoutException(code: 'E5', message: 'timeout'),
        isA<LfasrTimeoutException>(),
      );
    });

    test('异常类型继承关系正确', () {
      expect(
        LfasrNetworkException(code: 'E', message: 'm'),
        isA<LfasrException>(),
      );
      expect(
        LfasrParseException(code: 'E', message: 'm'),
        isA<LfasrException>(),
      );
      expect(
        LfasrTaskFailedException(code: 'E', message: 'm', failType: 0),
        isA<LfasrException>(),
      );
      expect(
        LfasrTimeoutException(code: 'E', message: 'm'),
        isA<LfasrException>(),
      );
    });
  });
}
