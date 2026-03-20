import 'order_status.dart';

/// 订单信息模型
///
/// 对应讯飞 LFASR API 查询结果中 content 层级的订单信息字段。
class OrderInfo {
  /// 订单号
  final String orderId;

  /// 订单状态
  final OrderStatus status;

  /// 失败类型，仅在 status 为 failed 时有值
  final int? failType;

  /// 原始音频时长（毫秒）
  final int? originalDuration;

  /// 实际处理时长（毫秒）
  final int? realDuration;

  OrderInfo({
    required this.orderId,
    required this.status,
    this.failType,
    this.originalDuration,
    this.realDuration,
  });

  /// 从 JSON Map 创建 [OrderInfo] 实例
  ///
  /// 解析自 API 响应的 content 层级，JSON 格式示例：
  /// ```json
  /// {
  ///   "orderId": "abc123",
  ///   "status": 4,
  ///   "failType": 0,
  ///   "originalDuration": 60000,
  ///   "realDuration": 30000
  /// }
  /// ```
  factory OrderInfo.fromJson(Map<String, dynamic> json) {
    return OrderInfo(
      orderId: json['orderId'] as String,
      status: OrderStatus.fromValue(json['status'] as int),
      failType: json['failType'] as int?,
      originalDuration: json['originalDuration'] as int?,
      realDuration: json['realDuration'] as int?,
    );
  }

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'orderId': orderId, 'status': status.value};
    if (failType != null) map['failType'] = failType;
    if (originalDuration != null) map['originalDuration'] = originalDuration;
    if (realDuration != null) map['realDuration'] = realDuration;
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderInfo &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId &&
          status == other.status &&
          failType == other.failType &&
          originalDuration == other.originalDuration &&
          realDuration == other.realDuration;

  @override
  int get hashCode =>
      orderId.hashCode ^
      status.hashCode ^
      failType.hashCode ^
      originalDuration.hashCode ^
      realDuration.hashCode;

  @override
  String toString() =>
      'OrderInfo(orderId: $orderId, status: $status, failType: $failType, '
      'originalDuration: $originalDuration, realDuration: $realDuration)';
}
