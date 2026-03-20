// Feature: xunfei-lfasr-sdk, Property 7: 数据模型序列化往返一致性
// Validates: Requirements 8.8
// For ALL valid data model instances (UploadResponse, GetResultResponse,
// OrderInfo, Sentence, Word), serializing via toJson() then deserializing
// via fromJson() should produce an equivalent object.
import 'package:glados/glados.dart';
import 'package:xunfei_asr/xunfei_asr.dart';

// ---------------------------------------------------------------------------
// Custom generators
// ---------------------------------------------------------------------------

/// Generator for [WordProperty] — pick from valid enum values only.
extension WordPropertyAny on Any {
  Generator<WordProperty> get wordProperty =>
      choose(WordProperty.values.toList());
}

/// Generator for [OrderStatus] — pick from valid enum values only.
extension OrderStatusAny on Any {
  Generator<OrderStatus> get orderStatus => choose(OrderStatus.values.toList());
}

/// Generator for [Word].
extension WordAny on Any {
  Generator<Word> get word => combine2(
    letterOrDigits, // text (non-empty safe strings)
    wordProperty,
    (String text, WordProperty prop) => Word(text: text, property: prop),
  );
}

/// Generator for [Sentence].
extension SentenceAny on Any {
  Generator<Sentence> get sentence => combine4(
    positiveIntOrZero, // beginTime
    positiveIntOrZero, // endTime
    positiveInt.nullable, // role (nullable)
    nonEmptyList(word), // words (at least one word)
    (int bg, int ed, int? role, List<Word> words) =>
        Sentence(beginTime: bg, endTime: ed, role: role, words: words),
  );
}

/// Generator for [UploadResponse].
extension UploadResponseAny on Any {
  Generator<UploadResponse> get uploadResponse => combine2(
    nonEmptyLetterOrDigits, // orderId
    positiveIntOrZero, // taskEstimateTime
    (String orderId, int time) =>
        UploadResponse(orderId: orderId, taskEstimateTime: time),
  );
}

/// Generator for [OrderInfo].
extension OrderInfoAny on Any {
  Generator<OrderInfo> get orderInfo => combine5(
    nonEmptyLetterOrDigits, // orderId
    orderStatus, // status
    positiveIntOrZero.nullable, // failType
    positiveIntOrZero.nullable, // originalDuration
    positiveIntOrZero.nullable, // realDuration
    (String id, OrderStatus s, int? ft, int? od, int? rd) => OrderInfo(
      orderId: id,
      status: s,
      failType: ft,
      originalDuration: od,
      realDuration: rd,
    ),
  );
}

/// Generator for [GetResultResponse].
extension GetResultResponseAny on Any {
  Generator<GetResultResponse> get getResultResponse => combine2(
    orderInfo,
    nonEmptyLetterOrDigits.nullable, // orderResult (nullable string)
    (OrderInfo info, String? result) =>
        GetResultResponse(orderInfo: info, orderResult: result),
  );
}

// ---------------------------------------------------------------------------
// Property tests
// ---------------------------------------------------------------------------

void main() {
  group('Property 7: 数据模型序列化往返一致性', () {
    Glados(any.word, ExploreConfig(numRuns: 100)).test(
      'Word roundtrip: fromJson(toJson()) == original',
      (Word word) {
        final restored = Word.fromJson(word.toJson());
        expect(restored, equals(word));
      },
    );

    Glados(any.sentence, ExploreConfig(numRuns: 100)).test(
      'Sentence roundtrip: fromJson(toJson()) == original',
      (Sentence sentence) {
        final restored = Sentence.fromJson(sentence.toJson());
        expect(restored, equals(sentence));
      },
    );

    Glados(any.uploadResponse, ExploreConfig(numRuns: 100)).test(
      'UploadResponse roundtrip: fromJson(toJson()) == original',
      (UploadResponse resp) {
        final restored = UploadResponse.fromJson(resp.toJson());
        expect(restored, equals(resp));
      },
    );

    Glados(any.orderInfo, ExploreConfig(numRuns: 100)).test(
      'OrderInfo roundtrip: fromJson(toJson()) == original',
      (OrderInfo info) {
        final restored = OrderInfo.fromJson(info.toJson());
        expect(restored, equals(info));
      },
    );

    Glados(any.getResultResponse, ExploreConfig(numRuns: 100)).test(
      'GetResultResponse roundtrip: fromJson(toJson()) == original',
      (GetResultResponse resp) {
        final restored = GetResultResponse.fromJson(resp.toJson());
        expect(restored, equals(resp));
      },
    );
  });
}
