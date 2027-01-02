import 'package:app/services/inspection_submit_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 検品画面の不変な状態 (State)
class InspectionState {
  final Map<String, int> items;
  final bool isSubmitting;
  final String? errorMessage;
  final String? lastMessage;

  const InspectionState({
    this.items = const {},
    this.isSubmitting = false,
    this.errorMessage,
    this.lastMessage,
  });

  int get totalQuantity => items.values.fold(0, (sum, qty) => sum + qty);

  InspectionState copyWith({
    Map<String, int>? items,
    bool? isSubmitting,
    String? errorMessage,
    String? lastMessage,
    bool clearMessages = false,
  }) {
    return InspectionState(
      items: items ?? this.items,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage ?? (clearMessages ? null : this.errorMessage),
      lastMessage: lastMessage ?? (clearMessages ? null : this.lastMessage),
    );
  }
}

/// DI 用 Provider（本番では HTTP 実装を注入し、テスト時は Fake に差し替える）
final inspectionApiClientProvider = Provider<InspectionApiClient>((ref) {
  throw UnimplementedError('inspectionApiClientProvider must be overridden');
});

/// 検品状態を管理する NotifierProvider
final inspectionProvider =
    NotifierProvider<InspectionNotifier, InspectionState>(
      InspectionNotifier.new,
    );

class InspectionNotifier extends Notifier<InspectionState> {
  @override
  InspectionState build() {
    // 初期状態を返す
    return const InspectionState();
  }

  /// 商品をスキャンして状態（不変 Map）を更新する
  void addItem(String janCode, {int quantity = 1}) {
    // 1. trimmed = janCode.trim() が 8文字未満、または quantity < 1 の場合、
    //    state = state.copyWith(clearMessages: true, errorMessage: '...') に更新して return
    // 2. 正常な場合、現在の state.items をコピーした新しい Map に対して
    //    .update(trimmed, (c) => c + quantity, ifAbsent: () => quantity) を行い、
    //    state = state.copyWith(items: Map.unmodifiable(nextItems), clearMessages: true) に更新する
    final trimmed = janCode.trim();
    if (trimmed.length < 8) {
      state = state.copyWith(
        clearMessages: true,
        errorMessage: '8文字以上で入力してください。',
      );
      return;
    }
    if (quantity < 1) {
      state = state.copyWith(
        clearMessages: true,
        errorMessage: '数量は1以上で入力してくだい。',
      );
      return;
    }

    final nextItems = Map<String, int>.from(state.items);
    nextItems.update(trimmed, (c) => c + quantity, ifAbsent: () => quantity);
    state = state.copyWith(
      items: Map.unmodifiable(nextItems),
      clearMessages: true,
    );
  }

  /// 検品データをサーバーへ送信する
  Future<void> submit() async {
    // 1. state.items が空なら state = state.copyWith(clearMessages: true, errorMessage: '送信する商品がありません') で return
    // 2. state = state.copyWith(isSubmitting: true, clearMessages: true);
    // 3. try:
    //      final apiClient = ref.read(inspectionApiClientProvider);
    //      await apiClient.submitItems(state.items);
    //      final total = state.totalQuantity;
    //      state = state.copyWith(items: const {}, isSubmitting: false, lastMessage: '送信完了: $total点');
    //    catch (e):
    //      state = state.copyWith(isSubmitting: false, errorMessage: '送信に失敗しました');
    if (state.items.isEmpty) {
      state = state.copyWith(clearMessages: true, errorMessage: '送信する商品がありません');
      return;
    }

    state = state.copyWith(isSubmitting: true, clearMessages: true);

    try {
      final apiClient = ref.read(inspectionApiClientProvider);
      await apiClient.submitItems(state.items);
      final total = state.totalQuantity;
      state = state.copyWith(
        items: const {},
        isSubmitting: false,
        lastMessage: '送信完了: $total点',
      );
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: '送信に失敗しました');
    }
  }
}
