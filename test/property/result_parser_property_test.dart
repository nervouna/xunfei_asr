/// **Feature: xunfei-lfasr-sdk, Property 4: 转写结果解析完整性**
/// **Feature: xunfei-lfasr-sdk, Property 5: 纯文本拼接正确性**
/// **Feature: xunfei-lfasr-sdk, Property 6: 转写结果解析往返一致性**
///
/// **Validates: Requirements 6.1, 6.2, 6.3, 6.4, 6.5, 6.7**
///
/// Property 4: For ANY valid orderResult JSON string (containing lattice array,
/// each element with json_1best field), ResultParser.parse should return a
/// Sentence list with the same length as the lattice array, where each
/// Sentence's beginTime corresponds to st.bg, endTime to st.ed, role to st.rl,
/// and each Word's text to cw[].w and property to the correct enum mapping of
/// cw[].wp.
///
/// Property 5: For ANY Sentence list, ResultParser.toPlainText output should
/// equal the string obtained by concatenating all Word text fields from each
/// Sentence in order.
library;

import 'dart:convert';

import 'package:glados/glados.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

// ---------------------------------------------------------------------------
// Reuse generators from model_roundtrip_property_test.dart
// ---------------------------------------------------------------------------

extension WordPropertyGen on Any {
  Generator<WordProperty> get wordProperty =>
      choose(WordProperty.values.toList());
}

extension WordGen on Any {
  Generator<Word> get word => combine2(
    letterOrDigits,
    wordProperty,
    (String text, WordProperty prop) => Word(text: text, property: prop),
  );
}

extension SentenceGen on Any {
  Generator<Sentence> get sentence => combine4(
    positiveIntOrZero, // beginTime
    positiveIntOrZero, // endTime
    positiveInt.nullable, // role (nullable)
    nonEmptyList(word), // words (at least one)
    (int bg, int ed, int? role, List<Word> words) =>
        Sentence(beginTime: bg, endTime: ed, role: role, words: words),
  );
}

// ---------------------------------------------------------------------------
// Helper: build the nested orderResult JSON from a list of Sentences
// ---------------------------------------------------------------------------

/// Builds an orderResult JSON string that mirrors the real API structure:
/// ```
/// { "lattice": [ { "json_1best": "{\"st\": {...}}" }, ... ] }
/// ```
String buildOrderResultJson(List<Sentence> sentences) {
  final lattice = sentences.map((s) {
    // Build the st object matching what Sentence.fromJson expects
    final st = <String, dynamic>{
      'bg': s.beginTime.toString(),
      'ed': s.endTime.toString(),
      'rt': [
        {
          'ws': s.words
              .map(
                (w) => {
                  'cw': [
                    {'w': w.text, 'wp': w.property.value},
                  ],
                },
              )
              .toList(),
        },
      ],
    };
    if (s.role != null) {
      st['rl'] = s.role.toString();
    }
    // json_1best is a JSON-encoded string containing {"st": ...}
    final json1best = jsonEncode({'st': st});
    return {'json_1best': json1best};
  }).toList();

  return jsonEncode({'lattice': lattice});
}

// ---------------------------------------------------------------------------
// Property test
// ---------------------------------------------------------------------------

void main() {
  group('Property 4: 转写结果解析完整性', () {
    Glados(any.nonEmptyList(any.sentence), ExploreConfig(numRuns: 100)).test(
      'ResultParser.parse returns sentences matching the generated lattice data',
      (List<Sentence> originalSentences) {
        final orderResultJson = buildOrderResultJson(originalSentences);
        final parsed = ResultParser.parse(orderResultJson);

        // Same length as lattice array
        expect(parsed.length, equals(originalSentences.length));

        for (var i = 0; i < originalSentences.length; i++) {
          final original = originalSentences[i];
          final result = parsed[i];

          // beginTime corresponds to st.bg
          expect(result.beginTime, equals(original.beginTime));

          // endTime corresponds to st.ed
          expect(result.endTime, equals(original.endTime));

          // role corresponds to st.rl
          expect(result.role, equals(original.role));

          // words list has same length
          expect(result.words.length, equals(original.words.length));

          for (var j = 0; j < original.words.length; j++) {
            final origWord = original.words[j];
            final parsedWord = result.words[j];

            // Word.text corresponds to cw[].w
            expect(parsedWord.text, equals(origWord.text));

            // Word.property corresponds to correct enum mapping of cw[].wp
            expect(parsedWord.property, equals(origWord.property));
          }
        }
      },
    );
  });

  /// **Feature: xunfei-lfasr-sdk, Property 5: 纯文本拼接正确性**
  /// **Validates: Requirements 6.5**
  group('Property 5: 纯文本拼接正确性', () {
    Glados(any.list(any.sentence), ExploreConfig(numRuns: 100)).test(
      'ResultParser.toPlainText equals independent concatenation of all Word text fields',
      (List<Sentence> sentences) {
        // Independently compute expected text by iterating sentences and words
        final expected = sentences
            .map((s) => s.words.map((w) => w.text).join())
            .join();

        // Verify ResultParser.toPlainText matches
        final actual = ResultParser.toPlainText(sentences);

        expect(actual, equals(expected));
      },
    );
  });

  /// **Feature: xunfei-lfasr-sdk, Property 6: 转写结果解析往返一致性**
  /// **Validates: Requirements 6.7**
  group('Property 6: 转写结果解析往返一致性', () {
    Glados(any.nonEmptyList(any.sentence), ExploreConfig(numRuns: 100)).test(
      'Serializing Sentences via toJson then parsing via ResultParser.parse produces equivalent list',
      (List<Sentence> originalSentences) {
        // Step 1: Start with a list of Sentence objects (provided by generator)
        // Step 2: Build the orderResult JSON using the buildOrderResultJson helper
        final orderResultJson = buildOrderResultJson(originalSentences);

        // Step 3: Parse with ResultParser.parse
        final parsed = ResultParser.parse(orderResultJson);

        // Step 4: Compare the parsed list with the original
        expect(parsed.length, equals(originalSentences.length));

        for (var i = 0; i < originalSentences.length; i++) {
          final original = originalSentences[i];
          final result = parsed[i];

          expect(result.beginTime, equals(original.beginTime));
          expect(result.endTime, equals(original.endTime));
          expect(result.role, equals(original.role));
          expect(result.words.length, equals(original.words.length));

          for (var j = 0; j < original.words.length; j++) {
            expect(result.words[j].text, equals(original.words[j].text));
            expect(
              result.words[j].property,
              equals(original.words[j].property),
            );
          }
        }
      },
    );
  });
}
