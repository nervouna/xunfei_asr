/// 上传可选参数配置。
class UploadOptions {
  /// 语言类型，默认中文
  final String? language;

  /// 回调地址
  final String? callbackUrl;

  /// 热词
  final String? hotWord;

  /// 角色分离类型
  final int? roleType;

  /// 角色数量
  final int? roleNum;

  /// 垂直领域
  final String? pd;

  /// 音频模式
  final String? audioMode;

  /// 结果类型
  final String? resultType;

  const UploadOptions({
    this.language,
    this.callbackUrl,
    this.hotWord,
    this.roleType,
    this.roleNum,
    this.pd,
    this.audioMode,
    this.resultType,
  });

  /// 将非空可选参数转为查询参数 Map。
  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    if (language != null) params['language'] = language!;
    if (callbackUrl != null) params['callbackUrl'] = callbackUrl!;
    if (hotWord != null) params['hotWord'] = hotWord!;
    if (roleType != null) params['roleType'] = roleType!.toString();
    if (roleNum != null) params['roleNum'] = roleNum!.toString();
    if (pd != null) params['pd'] = pd!;
    if (audioMode != null) params['audioMode'] = audioMode!;
    if (resultType != null) params['resultType'] = resultType!;
    return params;
  }
}
