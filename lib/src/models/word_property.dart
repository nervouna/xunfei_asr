/// 词语属性枚举
///
/// 对应讯飞 LFASR 转写结果中词语的 wp 字段值。
enum WordProperty {
  /// 正常文字
  normal('n'),

  /// 顺滑词
  smooth('s'),

  /// 标点
  punctuation('p'),

  /// 分段标记
  segment('g');

  /// API 返回的字符串属性值
  final String value;

  const WordProperty(this.value);

  /// 根据字符串值获取对应的 [WordProperty] 枚举
  ///
  /// 如果 [value] 不匹配任何已知属性，抛出 [ArgumentError]。
  factory WordProperty.fromValue(String value) {
    for (final property in WordProperty.values) {
      if (property.value == value) {
        return property;
      }
    }
    throw ArgumentError('Unknown WordProperty value: $value');
  }
}
