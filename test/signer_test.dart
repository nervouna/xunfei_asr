import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('Signer.generateSigna', () {
    test('produces correct signa for known inputs', () {
      const appId = 'testAppId';
      const secretKey = 'testSecretKey';
      const ts = '1234567890';

      // Independently compute expected value
      final md5Hex = md5.convert(utf8.encode(appId + ts)).toString();
      expect(md5Hex.length, 32);
      expect(md5Hex, md5Hex.toLowerCase());

      final hmacSha1 = Hmac(sha1, utf8.encode(secretKey));
      final hmacDigest = hmacSha1.convert(utf8.encode(md5Hex));
      final expected = base64.encode(hmacDigest.bytes);

      final result = Signer.generateSigna(
        appId: appId,
        secretKey: secretKey,
        ts: ts,
      );

      expect(result, expected);
    });

    test('is idempotent - same inputs produce same output', () {
      const appId = 'myApp';
      const secretKey = 'mySecret';
      const ts = '9999999999';

      final result1 = Signer.generateSigna(
        appId: appId,
        secretKey: secretKey,
        ts: ts,
      );
      final result2 = Signer.generateSigna(
        appId: appId,
        secretKey: secretKey,
        ts: ts,
      );

      expect(result1, result2);
    });

    test('different inputs produce different outputs', () {
      final result1 = Signer.generateSigna(
        appId: 'app1',
        secretKey: 'secret1',
        ts: '1000000000',
      );
      final result2 = Signer.generateSigna(
        appId: 'app2',
        secretKey: 'secret2',
        ts: '2000000000',
      );

      expect(result1, isNot(result2));
    });

    test('output is valid base64', () {
      final result = Signer.generateSigna(
        appId: 'app',
        secretKey: 'key',
        ts: '123',
      );

      // Should not throw
      final decoded = base64.decode(result);
      // HmacSHA1 produces 20 bytes
      expect(decoded.length, 20);
    });
  });
}
