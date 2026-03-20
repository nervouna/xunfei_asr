import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('Sentence', () {
    test('fromJson creates Sentence with correct fields', () {
      final json = {
        'bg': '0',
        'ed': '1500',
        'rl': '1',
        'rt': [
          {
            'ws': [
              {
                'cw': [
                  {'w': '你好', 'wp': 'n'},
                ],
              },
              {
                'cw': [
                  {'w': '，', 'wp': 'p'},
                ],
              },
              {
                'cw': [
                  {'w': '世界', 'wp': 'n'},
                ],
              },
            ],
          },
        ],
      };

      final sentence = Sentence.fromJson(json);

      expect(sentence.beginTime, 0);
      expect(sentence.endTime, 1500);
      expect(sentence.role, 1);
      expect(sentence.words.length, 3);
      expect(sentence.words[0].text, '你好');
      expect(sentence.words[0].property, WordProperty.normal);
      expect(sentence.words[1].text, '，');
      expect(sentence.words[1].property, WordProperty.punctuation);
      expect(sentence.words[2].text, '世界');
    });

    test('fromJson handles missing role (null rl)', () {
      final json = {
        'bg': '100',
        'ed': '200',
        'rt': [
          {
            'ws': [
              {
                'cw': [
                  {'w': 'hello', 'wp': 'n'},
                ],
              },
            ],
          },
        ],
      };

      final sentence = Sentence.fromJson(json);

      expect(sentence.role, isNull);
    });

    test('fromJson handles integer bg/ed values', () {
      final json = {
        'bg': 100,
        'ed': 200,
        'rt': [
          {
            'ws': [
              {
                'cw': [
                  {'w': 'test', 'wp': 'n'},
                ],
              },
            ],
          },
        ],
      };

      final sentence = Sentence.fromJson(json);

      expect(sentence.beginTime, 100);
      expect(sentence.endTime, 200);
    });

    test('text getter concatenates all word texts', () {
      final sentence = Sentence(
        beginTime: 0,
        endTime: 1000,
        words: [
          Word(text: '你好', property: WordProperty.normal),
          Word(text: '，', property: WordProperty.punctuation),
          Word(text: '世界', property: WordProperty.normal),
        ],
      );

      expect(sentence.text, '你好，世界');
    });

    test('text getter returns empty string for empty words', () {
      final sentence = Sentence(beginTime: 0, endTime: 0, words: []);

      expect(sentence.text, '');
    });

    test('toJson produces correct map', () {
      final sentence = Sentence(
        beginTime: 0,
        endTime: 1000,
        role: 2,
        words: [Word(text: '你好', property: WordProperty.normal)],
      );

      final json = sentence.toJson();

      expect(json['bg'], '0');
      expect(json['ed'], '1000');
      expect(json['rl'], '2');
      expect(json['rt'], isA<List>());
    });

    test('toJson omits rl when role is null', () {
      final sentence = Sentence(
        beginTime: 0,
        endTime: 1000,
        words: [Word(text: 'hi', property: WordProperty.normal)],
      );

      final json = sentence.toJson();

      expect(json.containsKey('rl'), isFalse);
    });

    test('fromJson/toJson roundtrip preserves data', () {
      final original = Sentence(
        beginTime: 100,
        endTime: 2000,
        role: 1,
        words: [
          Word(text: '测试', property: WordProperty.normal),
          Word(text: '。', property: WordProperty.punctuation),
        ],
      );

      final restored = Sentence.fromJson(original.toJson());

      expect(restored.beginTime, original.beginTime);
      expect(restored.endTime, original.endTime);
      expect(restored.role, original.role);
      expect(restored.words.length, original.words.length);
      expect(restored, original);
    });

    test('equality works correctly', () {
      final a = Sentence(
        beginTime: 0,
        endTime: 100,
        words: [Word(text: 'a', property: WordProperty.normal)],
      );
      final b = Sentence(
        beginTime: 0,
        endTime: 100,
        words: [Word(text: 'a', property: WordProperty.normal)],
      );
      final c = Sentence(
        beginTime: 0,
        endTime: 200,
        words: [Word(text: 'a', property: WordProperty.normal)],
      );

      expect(a, b);
      expect(a, isNot(c));
    });
  });
}
