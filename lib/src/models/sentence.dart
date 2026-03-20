import 'word.dart';

/// 单句识别结果模型
///
/// 对应讯飞 LFASR 转写结果中 `lattice` 数组的元素，
/// 解析自 `json_1best` 内的 `st` 对象。
class Sentence {
  /// 开始时间（毫秒），对应 JSON 中的 `bg` 字段
  final int beginTime;

  /// 结束时间（毫秒），对应 JSON 中的 `ed` 字段
  final int endTime;

  /// 角色编号，对应 JSON 中的 `rl` 字段，可为 null
  final int? role;

  /// 词语列表
  final List<Word> words;

  Sentence({
    required this.beginTime,
    required this.endTime,
    this.role,
    required this.words,
  });

  /// 获取本句纯文本，拼接所有词语的 text
  String get text => words.map((w) => w.text).join();

  /// 从 JSON Map 创建 [Sentence] 实例
  ///
  /// JSON 格式对应 `st` 对象：
  /// ```json
  /// {
  ///   "bg": "0",
  ///   "ed": "1000",
  ///   "rl": "1",
  ///   "rt": [{"ws": [{"cw": [{"w": "你好", "wp": "n"}]}]}]
  /// }
  /// ```
  factory Sentence.fromJson(Map<String, dynamic> json) {
    final bg = json['bg'];
    final ed = json['ed'];
    final rl = json['rl'];

    final beginTime = bg is String ? int.parse(bg) : bg as int;
    final endTime = ed is String ? int.parse(ed) : ed as int;
    final role = rl != null ? (rl is String ? int.parse(rl) : rl as int) : null;

    final List<Word> words = [];
    final rt = json['rt'] as List<dynamic>;
    for (final rtItem in rt) {
      final ws = rtItem['ws'] as List<dynamic>;
      for (final wsItem in ws) {
        final cw = wsItem['cw'] as List<dynamic>;
        for (final cwItem in cw) {
          words.add(Word.fromJson(cwItem as Map<String, dynamic>));
        }
      }
    }

    return Sentence(
      beginTime: beginTime,
      endTime: endTime,
      role: role,
      words: words,
    );
  }

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'bg': beginTime.toString(),
      'ed': endTime.toString(),
      'rt': [
        {
          'ws': words
              .map(
                (w) => {
                  'cw': [w.toJson()],
                },
              )
              .toList(),
        },
      ],
    };
    if (role != null) {
      map['rl'] = role.toString();
    }
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sentence &&
          runtimeType == other.runtimeType &&
          beginTime == other.beginTime &&
          endTime == other.endTime &&
          role == other.role &&
          _listEquals(words, other.words);

  @override
  int get hashCode =>
      beginTime.hashCode ^ endTime.hashCode ^ role.hashCode ^ words.hashCode;

  @override
  String toString() =>
      'Sentence(beginTime: $beginTime, endTime: $endTime, role: $role, words: $words)';

  static bool _listEquals(List<Word> a, List<Word> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
