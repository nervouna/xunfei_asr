import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('ResultParser.parse', () {
    test('parses valid orderResult with single lattice element', () {
      final orderResult = jsonEncode({
        'lattice': [
          {
            'json_1best': jsonEncode({
              'st': {
                'bg': '0',
                'ed': '1000',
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
                    ],
                  },
                ],
              },
            }),
          },
        ],
      });

      final sentences = ResultParser.parse(orderResult);

      expect(sentences.length, 1);
      expect(sentences[0].beginTime, 0);
      expect(sentences[0].endTime, 1000);
      expect(sentences[0].role, 1);
      expect(sentences[0].words.length, 2);
      expect(sentences[0].words[0].text, '你好');
      expect(sentences[0].words[0].property, WordProperty.normal);
      expect(sentences[0].words[1].text, '，');
      expect(sentences[0].words[1].property, WordProperty.punctuation);
    });

    test('parses valid orderResult with multiple lattice elements', () {
      final orderResult = jsonEncode({
        'lattice': [
          {
            'json_1best': jsonEncode({
              'st': {
                'bg': '0',
                'ed': '500',
                'rt': [
                  {
                    'ws': [
                      {
                        'cw': [
                          {'w': '第一句', 'wp': 'n'},
                        ],
                      },
                    ],
                  },
                ],
              },
            }),
          },
          {
            'json_1best': jsonEncode({
              'st': {
                'bg': '600',
                'ed': '1200',
                'rt': [
                  {
                    'ws': [
                      {
                        'cw': [
                          {'w': '第二句', 'wp': 'n'},
                        ],
                      },
                    ],
                  },
                ],
              },
            }),
          },
        ],
      });

      final sentences = ResultParser.parse(orderResult);

      expect(sentences.length, 2);
      expect(sentences[0].beginTime, 0);
      expect(sentences[0].endTime, 500);
      expect(sentences[0].words[0].text, '第一句');
      expect(sentences[1].beginTime, 600);
      expect(sentences[1].endTime, 1200);
      expect(sentences[1].words[0].text, '第二句');
    });

    test('parses sentence without role (rl is null)', () {
      final orderResult = jsonEncode({
        'lattice': [
          {
            'json_1best': jsonEncode({
              'st': {
                'bg': '100',
                'ed': '200',
                'rt': [
                  {
                    'ws': [
                      {
                        'cw': [
                          {'w': '测试', 'wp': 'n'},
                        ],
                      },
                    ],
                  },
                ],
              },
            }),
          },
        ],
      });

      final sentences = ResultParser.parse(orderResult);

      expect(sentences.length, 1);
      expect(sentences[0].role, isNull);
    });

    test('parses empty lattice array', () {
      final orderResult = jsonEncode({'lattice': []});

      final sentences = ResultParser.parse(orderResult);

      expect(sentences, isEmpty);
    });

    test('throws LfasrParseException for invalid JSON string', () {
      expect(
        () => ResultParser.parse('not valid json'),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when lattice is missing', () {
      final orderResult = jsonEncode({'other': 'data'});

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when json_1best is missing', () {
      final orderResult = jsonEncode({
        'lattice': [
          {'other': 'data'},
        ],
      });

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when json_1best is invalid JSON', () {
      final orderResult = jsonEncode({
        'lattice': [
          {'json_1best': 'not valid json'},
        ],
      });

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when json_1best is not a string', () {
      final orderResult = jsonEncode({
        'lattice': [
          {'json_1best': 123},
        ],
      });

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when st is missing', () {
      final orderResult = jsonEncode({
        'lattice': [
          {
            'json_1best': jsonEncode({'not_st': {}}),
          },
        ],
      });

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException when st is not an object', () {
      final orderResult = jsonEncode({
        'lattice': [
          {
            'json_1best': jsonEncode({'st': 'bad'}),
          },
        ],
      });

      expect(
        () => ResultParser.parse(orderResult),
        throwsA(isA<LfasrParseException>()),
      );
    });

    test('throws LfasrParseException for empty input', () {
      expect(() => ResultParser.parse(''), throwsA(isA<LfasrParseException>()));
    });

    test('LfasrParseException contains rawResponse', () {
      const invalidJson = 'not valid json';
      try {
        ResultParser.parse(invalidJson);
        fail('Should have thrown');
      } on LfasrParseException catch (e) {
        expect(e.code, 'PARSE_ERROR');
        expect(e.rawResponse, invalidJson);
      }
    });
  });

  group('ResultParser.toPlainText', () {
    test('joins all sentence texts', () {
      final sentences = [
        Sentence(
          beginTime: 0,
          endTime: 500,
          words: [
            Word(text: '你好', property: WordProperty.normal),
            Word(text: '，', property: WordProperty.punctuation),
          ],
        ),
        Sentence(
          beginTime: 600,
          endTime: 1200,
          words: [
            Word(text: '世界', property: WordProperty.normal),
            Word(text: '。', property: WordProperty.punctuation),
          ],
        ),
      ];

      final text = ResultParser.toPlainText(sentences);

      expect(text, '你好，世界。');
    });

    test('returns empty string for empty sentence list', () {
      expect(ResultParser.toPlainText([]), '');
    });

    test('handles single sentence', () {
      final sentences = [
        Sentence(
          beginTime: 0,
          endTime: 100,
          words: [Word(text: '测试', property: WordProperty.normal)],
        ),
      ];

      expect(ResultParser.toPlainText(sentences), '测试');
    });
  });
}
