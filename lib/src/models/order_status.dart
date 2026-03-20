/// 订单状态枚举
///
/// 对应讯飞 LFASR API 返回的 orderStatus 字段值。
enum OrderStatus {
  /// 已创建
  created(0),

  /// 处理中
  processing(3),

  /// 已完成
  completed(4),

  /// 失败
  failed(-1);

  /// API 返回的整数状态值
  final int value;

  const OrderStatus(this.value);

  /// 根据整数值获取对应的 [OrderStatus] 枚举
  ///
  /// 如果 [value] 不匹配任何已知状态，抛出 [ArgumentError]。
  factory OrderStatus.fromValue(int value) {
    for (final status in OrderStatus.values) {
      if (status.value == value) {
        return status;
      }
    }
    throw ArgumentError('Unknown OrderStatus value: $value');
  }
}
