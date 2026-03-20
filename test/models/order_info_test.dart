import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('OrderInfo', () {
    test('fromJson parses all fields correctly', () {
      final json = {
        'orderId': 'order-001',
        'status': 4,
        'failType': 0,
        'originalDuration': 60000,
        'realDuration': 30000,
      };

      final info = OrderInfo.fromJson(json);

      expect(info.orderId, 'order-001');
      expect(info.status, OrderStatus.completed);
      expect(info.failType, 0);
      expect(info.originalDuration, 60000);
      expect(info.realDuration, 30000);
    });

    test('fromJson handles optional fields as null', () {
      final json = {'orderId': 'order-002', 'status': 0};

      final info = OrderInfo.fromJson(json);

      expect(info.orderId, 'order-002');
      expect(info.status, OrderStatus.created);
      expect(info.failType, isNull);
      expect(info.originalDuration, isNull);
      expect(info.realDuration, isNull);
    });

    test('toJson serializes all fields', () {
      final info = OrderInfo(
        orderId: 'order-003',
        status: OrderStatus.failed,
        failType: 1,
        originalDuration: 120000,
        realDuration: 60000,
      );

      final json = info.toJson();

      expect(json['orderId'], 'order-003');
      expect(json['status'], -1);
      expect(json['failType'], 1);
      expect(json['originalDuration'], 120000);
      expect(json['realDuration'], 60000);
    });

    test('toJson omits null optional fields', () {
      final info = OrderInfo(
        orderId: 'order-004',
        status: OrderStatus.processing,
      );

      final json = info.toJson();

      expect(json.containsKey('failType'), isFalse);
      expect(json.containsKey('originalDuration'), isFalse);
      expect(json.containsKey('realDuration'), isFalse);
    });

    test('equality and hashCode', () {
      final a = OrderInfo(orderId: 'x', status: OrderStatus.completed);
      final b = OrderInfo(orderId: 'x', status: OrderStatus.completed);
      final c = OrderInfo(orderId: 'y', status: OrderStatus.completed);

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('fromJson with failed status', () {
      final json = {'orderId': 'fail-001', 'status': -1, 'failType': 2};

      final info = OrderInfo.fromJson(json);

      expect(info.status, OrderStatus.failed);
      expect(info.failType, 2);
    });
  });
}
