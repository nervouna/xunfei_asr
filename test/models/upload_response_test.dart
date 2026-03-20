import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('UploadResponse', () {
    test('fromJson parses correctly', () {
      final json = {'orderId': 'upload-001', 'taskEstimateTime': 120};

      final response = UploadResponse.fromJson(json);

      expect(response.orderId, 'upload-001');
      expect(response.taskEstimateTime, 120);
    });

    test('toJson serializes correctly', () {
      final response = UploadResponse(
        orderId: 'upload-002',
        taskEstimateTime: 60,
      );

      final json = response.toJson();

      expect(json['orderId'], 'upload-002');
      expect(json['taskEstimateTime'], 60);
    });

    test('equality and hashCode', () {
      final a = UploadResponse(orderId: 'x', taskEstimateTime: 10);
      final b = UploadResponse(orderId: 'x', taskEstimateTime: 10);
      final c = UploadResponse(orderId: 'x', taskEstimateTime: 20);

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('roundtrip fromJson/toJson', () {
      final original = UploadResponse(orderId: 'rt-001', taskEstimateTime: 45);
      final restored = UploadResponse.fromJson(original.toJson());

      expect(restored, equals(original));
    });
  });
}
