/// **Feature: xunfei-lfasr-sdk, Property 1: 签名公式正确性**
///
/// **Validates: Requirements 2.1, 2.3, 2.4**
///
/// For ANY appId, secretKey, and timestamp string, Signer.generateSigna output
/// should equal independently computed base64(HmacSHA1(MD5(appId + ts), secretKey)),
/// where the MD5 intermediate value is a 32-char lowercase hex string.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:glados/glados.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('Property 1: 签名公式正确性', () {
    Glados3<String, String, String>(
      any.nonEmptyLetterOrDigits,
      any.nonEmptyLetterOrDigits,
      any.nonEmptyLetterOrDigits,
      ExploreConfig(numRuns: 100),
    ).test(
      'signature formula correctness: generateSigna == base64(HmacSHA1(MD5(appId+ts), secretKey))',
      (String appId, String secretKey, String ts) {
        // Independently compute the expected signa
        final md5Hex = md5.convert(utf8.encode(appId + ts)).toString();

        // Verify MD5 intermediate value is 32-char lowercase hex
        expect(md5Hex.length, equals(32));
        expect(md5Hex, equals(md5Hex.toLowerCase()));
        expect(RegExp(r'^[0-9a-f]{32}$').hasMatch(md5Hex), isTrue);

        // Compute HmacSHA1 with secretKey
        final hmacSha1 = Hmac(sha1, utf8.encode(secretKey));
        final hmacDigest = hmacSha1.convert(utf8.encode(md5Hex));

        // Base64 encode
        final expected = base64.encode(hmacDigest.bytes);

        // Verify Signer.generateSigna matches
        final actual = Signer.generateSigna(
          appId: appId,
          secretKey: secretKey,
          ts: ts,
        );
        expect(actual, equals(expected));
      },
    );

    Glados3<String, String, String>(
      any.nonEmptyLetterOrDigits,
      any.nonEmptyLetterOrDigits,
      any.nonEmptyLetterOrDigits,
      ExploreConfig(numRuns: 100),
    ).test('idempotency: same inputs always produce same output', (
      String appId,
      String secretKey,
      String ts,
    ) {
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
      expect(result1, equals(result2));
    });
  });
}
