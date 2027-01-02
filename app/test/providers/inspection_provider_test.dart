import 'package:app/providers/inspection_provider.dart';
import 'package:app/services/inspection_submit_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeApiClient implements InspectionApiClient {
  bool shouldFail = false;
  int callCount = 0;

  @override
  Future<void> submitItems(Map<String, int> items) async {
    callCount++;
    if (shouldFail) {
      throw Exception('500 Server Error');
    }
  }
}

void main() {
  group('InspectionNotifier (Riverpod)', () {
    late _FakeApiClient fakeApi;
    late ProviderContainer container;

    setUp(() {
      fakeApi = _FakeApiClient();
      // Riverpod の強み: UI なしで DI を差し替えてテストコンテナを構築できる
      container = ProviderContainer(
        overrides: [inspectionApiClientProvider.overrideWithValue(fakeApi)],
      );
    });

    tearDown(() {
      // メモリリーク防止のためコンテナを破棄
      container.dispose();
    });

    test('初期状態は空で isSubmitting が false であること', () {
      final state = container.read(inspectionProvider);
      expect(state.items, isEmpty);
      expect(state.isSubmitting, isFalse);
    });

    test('addItem で有効な商品を追加すると items と totalQuantity が更新されること', () {
      // container.read(inspectionProvider.notifier).addItem('4901234567890', quantity: 2);
      // を実行し、container.read(inspectionProvider) の items と totalQuantity を検証してください。
      container
          .read(inspectionProvider.notifier)
          .addItem('4901234567890', quantity: 2);
      expect(container.read(inspectionProvider).items, {'4901234567890': 2});
      expect(container.read(inspectionProvider).totalQuantity, 2);
    });

    test('addItem で不正な JAN コードを渡すと errorMessage がセットされること', () {
      // '123' を渡したとき errorMessage が非 null になり、items が空のままであることを検証してください。
      container.read(inspectionProvider.notifier).addItem('123', quantity: 1);
      expect(container.read(inspectionProvider).items, isEmpty);
      expect(container.read(inspectionProvider).errorMessage, isNotNull);
    });

    test('submit() 成功時にカートが空になり lastMessage がセットされること', () async {
      // 商品を追加したあと await container.read(inspectionProvider.notifier).submit(); を実行し、
      // 1. fakeApi.callCount == 1
      // 2. state.items が空
      // 3. state.isSubmitting が false
      // 4. state.lastMessage が '送信完了: ...' を含むこと
      // を検証してください。
      container
          .read(inspectionProvider.notifier)
          .addItem('4901234567890', quantity: 2);
      await container.read(inspectionProvider.notifier).submit();
      expect(fakeApi.callCount, 1);
      expect(container.read(inspectionProvider).items, isEmpty);
      expect(container.read(inspectionProvider).isSubmitting, isFalse);
      expect(container.read(inspectionProvider).lastMessage, contains('送信完了:'));
    });

    test('submit() 失敗時に items が保持され errorMessage がセットされること', () async {
      // fakeApi.shouldFail = true にした状態で商品追加 → submit() を実行し、
      // state.items が消えずに残っており、state.errorMessage が非 null であることを検証してください。
      fakeApi.shouldFail = true;
      container
          .read(inspectionProvider.notifier)
          .addItem('4901234567890', quantity: 2);
      await container.read(inspectionProvider.notifier).submit();
      expect(container.read(inspectionProvider).items, isNotEmpty);
      expect(container.read(inspectionProvider).errorMessage, isNotNull);
    });
  });
}
