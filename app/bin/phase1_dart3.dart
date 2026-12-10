// ignore_for_file: avoid_print
// Phase 1 - Step 4: Dart 3 モダン構文 (Records, Patterns, sealed class, switch 式)
// 実行コマンド: cd app && dart run bin/phase1_dart3.dart

// 1. sealed class でスキャン結果の取り得る全パターンを定義
sealed class ScanResult {
  const ScanResult();
}

class ScanSuccess extends ScanResult {
  final String janCode;
  final String itemName;
  const ScanSuccess({required this.janCode, required this.itemName});
}

class ScanNotFound extends ScanResult {
  final String janCode;
  const ScanNotFound({required this.janCode});
}

class ScanNetworkError extends ScanResult {
  final int statusCode;
  const ScanNetworkError({required this.statusCode});
}

/// 2. switch 式による網羅的なハンドリング
String formatScanMessage(ScanResult result) {
  // (1): Dart 3 の switch 式とオブジェクトパターンを使って、
  // ScanResult の 3 パターンを網羅的に文字列へ変換してください。
  // ヒント:
  // return switch (result) {
  //   ScanSuccess(:final janCode, :final itemName) => ...,
  //   ScanNotFound(:final janCode) => ...,
  //   ScanNetworkError(:final statusCode) => ...,
  // };
  return switch (result) {
    ScanSuccess(janCode: final janCode, itemName: final itemName) =>
      '✓ $itemName ($janCode)',
    ScanNotFound(janCode: final janCode) => '✗ 商品が見つかりません ($janCode)',
    ScanNetworkError(statusCode: final statusCode) =>
      '✗ ネットワークエラー ($statusCode)',
  };
}

/// 3. Records を使った多値返却（集計サマリー）
// (2): 戻り値の型を Record `({int successCount, int errorCount})` にして、
// results の中の ScanSuccess の件数と、それ以外（エラー系）の件数を集計して返してください。
({int successCount, int errorCount}) summarizeResults(
  List<ScanResult> results,
) {
  var successCount = 0;
  var errorCount = 0;
  for (final r in results) {
    switch (r) {
      case ScanSuccess():
        successCount++;
      case ScanNotFound() || ScanNetworkError():
        errorCount++;
    }
  }
  return (successCount: successCount, errorCount: errorCount);
}

void main() {
  final results = <ScanResult>[
    const ScanSuccess(janCode: '4901234567890', itemName: 'ミネラルウォーター'),
    const ScanNotFound(janCode: '9999999999999'),
    const ScanNetworkError(statusCode: 503),
    const ScanSuccess(janCode: '4901234567891', itemName: '緑茶 500ml'),
  ];

  print('=== 1. sealed class + switch 式 ===');
  for (final r in results) {
    print(formatScanMessage(r));
  }

  print('\n=== 2. Records と分割代入 (Destructuring) ===');
  // (3): summarizeResults(results) の結果を Record の分割代入
  // `final (:successCount, :errorCount) = ...` で受け取り、出力してください。
  final (:successCount, :errorCount) = summarizeResults(results);
  print('successCount: $successCount');
  print('errorCount: $errorCount');
}
