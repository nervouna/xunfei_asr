import 'order_info.dart';

/// 查询转写结果响应模型
///
/// 对应讯飞 LFASR API 查询结果的 content 层级数据。
/// 当订单状态为 completed(4) 时，[orderResult] 包含原始转写结果 JSON 字符串。
class GetResultResponse {
  /// 订单信息
  final OrderInfo orderInfo;

  /// 原始转写结果 JSON 字符串，仅在 status==4 时有值
  final String? orderResult;

  GetResultResponse({required this.orderInfo, this.orderResult});

  /// 从 JSON Map 创建 [GetResultResponse] 实例
  ///
  /// 解析自 API 响应的 content 层级，JSON 格式示例：
  /// ```json
  /// {
  ///   "orderInfo": {
  ///     "orderId": "abc123",
  ///     "status": 4,
  ///     "failType": 0,
  ///     "originalDuration": 60000,
  ///     "realDuration": 30000
  ///   },
  ///   "orderResult": "{\"lattice\": [...]}"
  /// }
  /// ```
  factory GetResultResponse.fromJson(Map<String, dynamic> json) {
    return GetResultResponse(
      orderInfo: OrderInfo.fromJson(json['orderInfo'] as Map<String, dynamic>),
      orderResult: json['orderResult'] as String?,
    );
  }

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'orderInfo': orderInfo.toJson()};
    if (orderResult != null) map['orderResult'] = orderResult;
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetResultResponse &&
          runtimeType == other.runtimeType &&
          orderInfo == other.orderInfo &&
          orderResult == other.orderResult;

  @override
  int get hashCode => orderInfo.hashCode ^ orderResult.hashCode;

  @override
  String toString() =>
      'GetResultResponse(orderInfo: $orderInfo, orderResult: $orderResult)';
}
