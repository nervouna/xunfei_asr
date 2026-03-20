import 'dart:convert';

import 'exceptions.dart';
import 'models/sentence.dart';

/// 讯飞 LFASR 转写结果解析模块
///
/// 负责将 API 返回的多层嵌套 JSON 解析为结构化的 [Sentence] 列表，
/// 并提供纯文本拼接功能。
class ResultParser {
  /// 解析 orderResult JSON 字符串为句子列表
  ///
  /// JSON 解析路径：
  /// ```
  /// orderResult (string, JSON decode)
  /// └── lattice (array)
  ///     └── [n] (object)
  ///         └── json_1best (string, JSON decode)
  ///             └── st (object) → Sentence.fromJson
  /// ```
  ///
  /// 如果 JSON 无效或结构不符合预期，抛出 [LfasrParseException]。
  static List<Sentence> parse(String orderResultJson) {
    try {
      final dynamic decoded = jsonDecode(orderResultJson);
      if (decoded is! Map<String, dynamic>) {
        throw LfasrParseException(
          code: 'PARSE_ERROR',
          message: 'orderResult is not a JSON object',
          rawResponse: orderResultJson,
        );
      }

      final lattice = decoded['lattice'];
      if (lattice is! List) {
        throw LfasrParseException(
          code: 'PARSE_ERROR',
          message: 'lattice field is missing or not an array',
          rawResponse: orderResultJson,
        );
      }

      final List<Sentence> sentences = [];
      for (final item in lattice) {
        final json1best = item['json_1best'];
        if (json1best is! String) {
          throw LfasrParseException(
            code: 'PARSE_ERROR',
            message: 'json_1best field is missing or not a string',
            rawResponse: orderResultJson,
          );
        }

        final dynamic stDecoded = jsonDecode(json1best);
        if (stDecoded is! Map<String, dynamic>) {
          throw LfasrParseException(
            code: 'PARSE_ERROR',
            message: 'json_1best content is not a JSON object',
            rawResponse: orderResultJson,
          );
        }

        final st = stDecoded['st'];
        if (st is! Map<String, dynamic>) {
          throw LfasrParseException(
            code: 'PARSE_ERROR',
            message: 'st field is missing or not an object',
            rawResponse: orderResultJson,
          );
        }

        sentences.add(Sentence.fromJson(st));
      }

      return sentences;
    } on FormatException catch (e) {
      throw LfasrParseException(
        code: 'PARSE_ERROR',
        message: 'Invalid JSON: ${e.message}',
        rawResponse: orderResultJson,
      );
    } on LfasrParseException {
      rethrow;
    } catch (e) {
      throw LfasrParseException(
        code: 'PARSE_ERROR',
        message: 'Failed to parse orderResult: $e',
        rawResponse: orderResultJson,
      );
    }
  }

  /// 将句子列表拼接为纯文本字符串
  ///
  /// 按顺序拼接每个 [Sentence] 的 [Sentence.text]（即所有 Word 的 text）。
  static String toPlainText(List<Sentence> sentences) {
    return sentences.map((s) => s.text).join();
  }
}
