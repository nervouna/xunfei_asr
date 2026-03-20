import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('UploadOptions', () {
    test('toQueryParameters returns empty map when all fields are null', () {
      const options = UploadOptions();
      expect(options.toQueryParameters(), isEmpty);
    });

    test('toQueryParameters includes only non-null string fields', () {
      const options = UploadOptions(language: 'cn', pd: 'tech');
      final params = options.toQueryParameters();
      expect(params, {'language': 'cn', 'pd': 'tech'});
    });

    test('toQueryParameters converts int fields to strings', () {
      const options = UploadOptions(roleType: 1, roleNum: 2);
      final params = options.toQueryParameters();
      expect(params, {'roleType': '1', 'roleNum': '2'});
    });

    test('toQueryParameters includes all non-null fields', () {
      const options = UploadOptions(
        language: 'en',
        callbackUrl: 'https://example.com/callback',
        hotWord: '讯飞',
        roleType: 1,
        roleNum: 3,
        pd: 'court',
        audioMode: 'fileStream',
        resultType: 'transfer',
      );
      final params = options.toQueryParameters();
      expect(params, {
        'language': 'en',
        'callbackUrl': 'https://example.com/callback',
        'hotWord': '讯飞',
        'roleType': '1',
        'roleNum': '3',
        'pd': 'court',
        'audioMode': 'fileStream',
        'resultType': 'transfer',
      });
    });

    test('toQueryParameters excludes null fields among mixed values', () {
      const options = UploadOptions(language: 'cn', roleType: 2);
      final params = options.toQueryParameters();
      expect(params.length, 2);
      expect(params.containsKey('callbackUrl'), isFalse);
      expect(params.containsKey('hotWord'), isFalse);
      expect(params.containsKey('roleNum'), isFalse);
      expect(params.containsKey('pd'), isFalse);
      expect(params.containsKey('audioMode'), isFalse);
      expect(params.containsKey('resultType'), isFalse);
    });
  });
}
