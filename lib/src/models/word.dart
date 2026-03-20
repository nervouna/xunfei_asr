import 'word_property.dart';

/// 单个词语模型
///
/// 对应讯飞 LFASR 转写结果中 `cw` 数组的元素。
class Word {
  /// 词语文本内容，对应 JSON 中的 `w` 字段
  final String text;

  /// 词语属性，对应 JSON 中的 `wp` 字段
  final WordProperty property;

  Word({required this.text, required this.property});

  /// 从 JSON Map 创建 [Word] 实例
  ///
  /// JSON 格式：`{"w": "你好", "wp": "n"}`
  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      text: json['w'] as String,
      property: WordProperty.fromValue(json['wp'] as String),
    );
  }

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() {
    return {'w': text, 'wp': property.value};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Word &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          property == other.property;

  @override
  int get hashCode => text.hashCode ^ property.hashCode;

  @override
  String toString() => 'Word(text: $text, property: $property)';
}
