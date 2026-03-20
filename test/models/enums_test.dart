import 'package:flutter_test/flutter_test.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

void main() {
  group('OrderStatus', () {
    test('has correct values', () {
      expect(OrderStatus.created.value, 0);
      expect(OrderStatus.processing.value, 3);
      expect(OrderStatus.completed.value, 4);
      expect(OrderStatus.failed.value, -1);
    });

    test('fromValue returns correct enum for known values', () {
      expect(OrderStatus.fromValue(0), OrderStatus.created);
      expect(OrderStatus.fromValue(3), OrderStatus.processing);
      expect(OrderStatus.fromValue(4), OrderStatus.completed);
      expect(OrderStatus.fromValue(-1), OrderStatus.failed);
    });

    test('fromValue throws ArgumentError for unknown value', () {
      expect(() => OrderStatus.fromValue(1), throwsArgumentError);
      expect(() => OrderStatus.fromValue(99), throwsArgumentError);
      expect(() => OrderStatus.fromValue(-2), throwsArgumentError);
    });
  });

  group('WordProperty', () {
    test('has correct values', () {
      expect(WordProperty.normal.value, 'n');
      expect(WordProperty.smooth.value, 's');
      expect(WordProperty.punctuation.value, 'p');
      expect(WordProperty.segment.value, 'g');
    });

    test('fromValue returns correct enum for known values', () {
      expect(WordProperty.fromValue('n'), WordProperty.normal);
      expect(WordProperty.fromValue('s'), WordProperty.smooth);
      expect(WordProperty.fromValue('p'), WordProperty.punctuation);
      expect(WordProperty.fromValue('g'), WordProperty.segment);
    });

    test('fromValue throws ArgumentError for unknown value', () {
      expect(() => WordProperty.fromValue('x'), throwsArgumentError);
      expect(() => WordProperty.fromValue(''), throwsArgumentError);
      expect(() => WordProperty.fromValue('normal'), throwsArgumentError);
    });
  });
}
