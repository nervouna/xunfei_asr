/// 上传响应模型
///
/// 对应讯飞 LFASR API 上传成功后 content 层级的响应数据。
class UploadResponse {
  /// 订单号，用于后续查询转写结果
  final String orderId;

  /// 预估任务完成时间（秒）
  final int taskEstimateTime;

  UploadResponse({required this.orderId, required this.taskEstimateTime});

  /// 从 JSON Map 创建 [UploadResponse] 实例
  ///
  /// 解析自 API 响应的 content 层级，JSON 格式示例：
  /// ```json
  /// {
  ///   "orderId": "abc123",
  ///   "taskEstimateTime": 60
  /// }
  /// ```
  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    return UploadResponse(
      orderId: json['orderId'] as String,
      taskEstimateTime: json['taskEstimateTime'] as int,
    );
  }

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() {
    return {'orderId': orderId, 'taskEstimateTime': taskEstimateTime};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UploadResponse &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId &&
          taskEstimateTime == other.taskEstimateTime;

  @override
  int get hashCode => orderId.hashCode ^ taskEstimateTime.hashCode;

  @override
  String toString() =>
      'UploadResponse(orderId: $orderId, taskEstimateTime: $taskEstimateTime)';
}
