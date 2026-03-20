import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/src/exceptions.dart';

void main() {
  group('LfasrException', () {
    test('stores code and message', () {
      final e = LfasrException(code: '100001', message: 'some error');
      expect(e.code, '100001');
      expect(e.message, 'some error');
    });

    test('implements Exception', () {
      final e = LfasrException(code: '0', message: 'msg');
      expect(e, isA<Exception>());
    });

    test('toString includes code and message', () {
      final e = LfasrException(code: 'ERR', message: 'fail');
      expect(e.toString(), 'LfasrException(code: ERR, message: fail)');
    });
  });

  group('LfasrNetworkException', () {
    test('stores httpStatusCode', () {
      final e = LfasrNetworkException(
        code: 'NETWORK',
        message: 'timeout',
        httpStatusCode: 503,
      );
      expect(e.code, 'NETWORK');
      expect(e.message, 'timeout');
      expect(e.httpStatusCode, 503);
    });

    test('httpStatusCode defaults to null', () {
      final e = LfasrNetworkException(code: 'NET', message: 'err');
      expect(e.httpStatusCode, isNull);
    });

    test('is a subtype of LfasrException', () {
      final e = LfasrNetworkException(code: 'N', message: 'm');
      expect(e, isA<LfasrException>());
    });

    test('toString includes httpStatusCode', () {
      final e = LfasrNetworkException(
        code: 'NET',
        message: 'bad',
        httpStatusCode: 500,
      );
      expect(
        e.toString(),
        'LfasrNetworkException(code: NET, message: bad, httpStatusCode: 500)',
      );
    });
  });

  group('LfasrParseException', () {
    test('stores rawResponse', () {
      final e = LfasrParseException(
        code: 'PARSE',
        message: 'invalid json',
        rawResponse: '{bad}',
      );
      expect(e.rawResponse, '{bad}');
    });

    test('rawResponse defaults to null', () {
      final e = LfasrParseException(code: 'P', message: 'm');
      expect(e.rawResponse, isNull);
    });

    test('is a subtype of LfasrException', () {
      final e = LfasrParseException(code: 'P', message: 'm');
      expect(e, isA<LfasrException>());
    });

    test('toString includes rawResponse', () {
      final e = LfasrParseException(
        code: 'PARSE',
        message: 'err',
        rawResponse: 'raw',
      );
      expect(
        e.toString(),
        'LfasrParseException(code: PARSE, message: err, rawResponse: raw)',
      );
    });
  });

  group('LfasrTaskFailedException', () {
    test('stores failType', () {
      final e = LfasrTaskFailedException(
        code: 'FAIL',
        message: 'task failed',
        failType: 2,
      );
      expect(e.failType, 2);
    });

    test('is a subtype of LfasrException', () {
      final e = LfasrTaskFailedException(code: 'F', message: 'm', failType: 1);
      expect(e, isA<LfasrException>());
    });

    test('toString includes failType', () {
      final e = LfasrTaskFailedException(
        code: 'FAIL',
        message: 'err',
        failType: 3,
      );
      expect(
        e.toString(),
        'LfasrTaskFailedException(code: FAIL, message: err, failType: 3)',
      );
    });
  });

  group('LfasrTimeoutException', () {
    test('stores code and message', () {
      final e = LfasrTimeoutException(code: 'TIMEOUT', message: 'timed out');
      expect(e.code, 'TIMEOUT');
      expect(e.message, 'timed out');
    });

    test('is a subtype of LfasrException', () {
      final e = LfasrTimeoutException(code: 'T', message: 'm');
      expect(e, isA<LfasrException>());
    });

    test('toString includes code and message', () {
      final e = LfasrTimeoutException(code: 'TO', message: 'slow');
      expect(e.toString(), 'LfasrTimeoutException(code: TO, message: slow)');
    });
  });
}
