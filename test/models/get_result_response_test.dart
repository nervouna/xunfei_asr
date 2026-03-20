import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('GetResultResponse', () {
    test('fromJson parses completed response with orderResult', () {
      final json = {
        'orderInfo': {
          'orderId': 'res-001',
          'status': 4,
          'originalDuration': 60000,
          'realDuration': 30000,
        },
        'orderResult': '{"lattice": []}',
      };

      final response = GetResultResponse.fromJson(json);

      expect(response.orderInfo.orderId, 'res-001');
      expect(response.orderInfo.status, OrderStatus.completed);
      expect(response.orderResult, '{"lattice": []}');
    });

    test('fromJson parses processing response without orderResult', () {
      final json = {
        'orderInfo': {'orderId': 'res-002', 'status': 3},
      };

      final response = GetResultResponse.fromJson(json);

      expect(response.orderInfo.status, OrderStatus.processing);
      expect(response.orderResult, isNull);
    });

    test('toJson serializes with orderResult', () {
      final response = GetResultResponse(
        orderInfo: OrderInfo(orderId: 'res-003', status: OrderStatus.completed),
        orderResult: '{"lattice": []}',
      );

      final json = response.toJson();

      expect(json['orderInfo'], isA<Map<String, dynamic>>());
      expect(json['orderResult'], '{"lattice": []}');
    });

    test('toJson omits null orderResult', () {
      final response = GetResultResponse(
        orderInfo: OrderInfo(
          orderId: 'res-004',
          status: OrderStatus.processing,
        ),
      );

      final json = response.toJson();

      expect(json.containsKey('orderResult'), isFalse);
    });

    test('equality and hashCode', () {
      final info = OrderInfo(orderId: 'eq-001', status: OrderStatus.completed);
      final a = GetResultResponse(orderInfo: info, orderResult: 'data');
      final b = GetResultResponse(orderInfo: info, orderResult: 'data');
      final c = GetResultResponse(orderInfo: info, orderResult: 'other');

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('roundtrip fromJson/toJson', () {
      final original = GetResultResponse(
        orderInfo: OrderInfo(
          orderId: 'rt-001',
          status: OrderStatus.completed,
          failType: 0,
          originalDuration: 5000,
          realDuration: 2500,
        ),
        orderResult: '{"lattice": []}',
      );
      final restored = GetResultResponse.fromJson(original.toJson());

      expect(restored, equals(original));
    });
  });
}
