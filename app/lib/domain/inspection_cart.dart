/// Phase 3 - Step 2:
/// ハンディターミナルの検品カート（純粋な Dart ドメインロジック）
/// TDD（テストファースト）で実装するため、初期状態では UnimplementedError を投げます。
class InspectionCart {
  final Map<String, int> _quantities = {};

  /// カート内の商品一覧（外部からの直接変更を防ぐため不変ビューを返す）
  Map<String, int> get items => Map.unmodifiable(_quantities);

  /// カート内の合計数量
  int get totalQuantity {
    // _quantities の合計数量を返すように実装してください。
    return _quantities.values.fold(0, (sum, qty) => sum + qty);
  }

  /// 商品をスキャンしてカートに追加する
  /// - [janCode] は trim 後に 8 文字以上必須（違反時は ArgumentError）
  /// - [quantity] は 1 以上必須（違反時は ArgumentError）
  /// - 既に同じ janCode がある場合は数量を加算する
  void add(String janCode, {int quantity = 1}) {
    // バリデーションと加算ロジックを実装してください。
    final trimmed = janCode.trim();
    if (trimmed.length < 8) {
      throw ArgumentError('JANコードは8文字以上です');
    }
    if (quantity < 1) {
      throw ArgumentError('数量は1以上です');
    }

    _quantities.update(
      trimmed,
      (current) => current + quantity,
      ifAbsent: () => quantity,
    );
  }

  /// カートを空にする
  void clear() {
    // _quantities.clear() を実装してください。
    _quantities.clear();
  }
}
