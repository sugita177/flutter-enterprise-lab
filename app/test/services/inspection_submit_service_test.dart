import 'package:app/domain/inspection_cart.dart';
import 'package:app/services/inspection_submit_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// テスト用の偽 API クライアント（Fake + Stub）
class FakeInspectionApiClient implements InspectionApiClient {
  bool shouldFail = false;
  int callCount = 0;
  Map<String, int>? lastSubmittedItems;

  @override
  Future<void> submitItems(Map<String, int> items) async {
    callCount++;
    if (shouldFail) {
      throw Exception('500 Internal Server Error');
    }
    // 送信時のスナップショットを保存（あとから cart.clear() されても比較できるようにコピー）
    lastSubmittedItems = Map<String, int>.from(items);
  }
}

void main() {
  group('InspectionSubmitService', () {
    late FakeInspectionApiClient fakeApi;
    late InspectionSubmitService service;
    late InspectionCart cart;

    setUp(() {
      fakeApi = FakeInspectionApiClient();
      service = InspectionSubmitService(fakeApi);
      cart = InspectionCart();
    });

    test('カートが空のときは API を呼ばずに SubmitEmptyCart を返すこと', () async {
      // service.submit(cart) を await し、
      // 結果が SubmitEmptyCart であること（isA<SubmitEmptyCart>()）と
      // fakeApi.callCount == 0 であることを検証してください。
      final result = await service.submit(cart);
      expect(result, isA<SubmitEmptyCart>());
      expect(fakeApi.callCount, equals(0));
    });

    test('送信成功時は SubmitSuccess を返し、カートが空になること', () async {
      // cart.add('4901234567890', quantity: 3) したあと service.submit(cart) を実行し、
      // 1. 結果が SubmitSuccess かつ submittedCount == 3 であること
      // 2. fakeApi.callCount == 1 で、lastSubmittedItems['4901234567890'] == 3 であること
      // 3. cart.items が空（isEmpty）になっていること
      // を検証してください。
      cart.add('4901234567890', quantity: 3);
      final result = await service.submit(cart);
      expect(
        result,
        isA<SubmitSuccess>().having(
          (r) => r.submittedCount,
          'submittedCount',
          3,
        ),
      );
      expect(fakeApi.callCount, equals(1));
      expect(fakeApi.lastSubmittedItems, {'4901234567890': 3});
      expect(cart.items, isEmpty);
    });

    test('API 送信失敗時は SubmitFailure を返し、カートの中身が残っていること', () async {
      // fakeApi.shouldFail = true にしてから cart に商品を追加して submit し、
      // 1. 結果が SubmitFailure であること
      // 2. cart.totalQuantity == 2 のまま消えずに残っていること
      // を検証してください。
      fakeApi.shouldFail = true;
      cart.add('12345678', quantity: 2);
      final result = await service.submit(cart);
      expect(result, isA<SubmitFailure>());
      expect(cart.totalQuantity, equals(2));
    });
  });
}
