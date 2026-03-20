import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('Word', () {
    test('fromJson creates Word with correct fields', () {
      final json = {'w': '你好', 'wp': 'n'};
      final word = Word.fromJson(json);

      expect(word.text, '你好');
      expect(word.property, WordProperty.normal);
    });

    test('fromJson handles all WordProperty types', () {
      expect(
        Word.fromJson({'w': 'text', 'wp': 'n'}).property,
        WordProperty.normal,
      );
      expect(
        Word.fromJson({'w': 'text', 'wp': 's'}).property,
        WordProperty.smooth,
      );
      expect(
        Word.fromJson({'w': '，', 'wp': 'p'}).property,
        WordProperty.punctuation,
      );
      expect(
        Word.fromJson({'w': '', 'wp': 'g'}).property,
        WordProperty.segment,
      );
    });

    test('toJson produces correct map', () {
      final word = Word(text: '世界', property: WordProperty.normal);
      final json = word.toJson();

      expect(json, {'w': '世界', 'wp': 'n'});
    });

    test('fromJson/toJson roundtrip preserves data', () {
      final original = Word(text: '测试', property: WordProperty.punctuation);
      final restored = Word.fromJson(original.toJson());

      expect(restored.text, original.text);
      expect(restored.property, original.property);
      expect(restored, original);
    });

    test('equality works correctly', () {
      final a = Word(text: 'hello', property: WordProperty.normal);
      final b = Word(text: 'hello', property: WordProperty.normal);
      final c = Word(text: 'world', property: WordProperty.normal);

      expect(a, b);
      expect(a, isNot(c));
    });

    test('fromJson throws on unknown wp value', () {
      expect(
        () => Word.fromJson({'w': 'text', 'wp': 'unknown'}),
        throwsArgumentError,
      );
    });
  });
}
