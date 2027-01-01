import 'package:app/domain/inspection_cart.dart';

/// 外部 API クライアントの抽象インターフェース（DIP: 依存性逆転）
/// 本番は HTTP クライアント、テスト時は Fake / Stub に差し替える。
abstract interface class InspectionApiClient {
  Future<void> submitItems(Map<String, int> items);
}

/// 送信結果の網羅的表現 (Dart 3 sealed class)
sealed class SubmitResult {
  const SubmitResult();
}

class SubmitSuccess extends SubmitResult {
  final int submittedCount;
  const SubmitSuccess(this.submittedCount);
}

class SubmitEmptyCart extends SubmitResult {
  const SubmitEmptyCart();
}

class SubmitFailure extends SubmitResult {
  final String message;
  const SubmitFailure(this.message);
}

/// Phase 3 - Step 3:
/// 検品データをサーバーへ送信するユースケース／サービス
class InspectionSubmitService {
  final InspectionApiClient _apiClient;

  const InspectionSubmitService(this._apiClient);

  /// カートの内容を送信する。
  /// - カートが空なら API を呼ばずに SubmitEmptyCart を返す
  /// - 送信成功ならカートを空にして SubmitSuccess(送信総数) を返す
  /// - API 例外時はカートを空にせず SubmitFailure を返す
  Future<SubmitResult> submit(InspectionCart cart) async {
    // 上記の仕様通りに実装してください。
    // ヒント: try-catch を使い、成功時は `final total = cart.totalQuantity; cart.clear();` の順序に注意！
    if (cart.items.isEmpty) {
      return const SubmitEmptyCart();
    }
    try {
      await _apiClient.submitItems(cart.items);
      final total = cart.totalQuantity;
      cart.clear();
      return SubmitSuccess(total);
    } catch (e) {
      return SubmitFailure('検品データ登録に失敗しました');
    }
  }
}
