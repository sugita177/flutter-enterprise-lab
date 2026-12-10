// ignore_for_file: avoid_print
// Phase 1 - Step 5: 非同期処理 (Future / async-await と Stream / StreamController)
// 実行コマンド: cd app && dart run bin/phase1_async.dart

import 'dart:async';

/// 1. Future: 商品マスタ問い合わせを模擬する非同期関数
Future<String> fetchItemName(String janCode) async {
  // 擬似的な通信遅延
  await Future<void>.delayed(const Duration(milliseconds: 200));

  if (janCode == '9999999999999') {
    throw Exception('商品マスタに未登録です: $janCode');
  }
  return '商品($janCode)';
}

/// 2. StreamController: バーコード連続スキャンを模擬するクラス
class MockBarcodeScanner {
  // (1): String を流す StreamController を定義してください。
  // 外部には stream のみを公開し、controller 自体は private (_controller) にしましょう。
  final _controller = StreamController<String>();

  Stream<String> get scans => _controller.stream;

  Future<void> simulateScanning() async {
    final codes = ['4901234567890', '4901234567891', '9999999999999'];
    for (final code in codes) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      // (2): _controller.add(code) でスキャンイベントを流してください。
      _controller.add(code);
    }
    // (3): すべてのイベントを流し終えたら _controller.close() を呼んでストリームを終了してください。
    await _controller.close();
  }
}

Future<void> main() async {
  print('=== 1. Future と try-catch (単発の非同期処理) ===');
  // (4): fetchItemName('4901234567890') と fetchItemName('9999999999999') を
  // try-catch 付きで await し、成功時は商品名、失敗時はエラーメッセージを出力してください。
  for (final code in ['4901234567890', '9999999999999']) {
    try {
      final name = await fetchItemName(code);
      print('success - name: $name, code: $code');
    } catch (e) {
      print('failure - code: $code');
    }
  }

  print('\n=== 2. Stream と連続スキャン処理 ===');
  final scanner = MockBarcodeScanner();

  // (5): scanner.scans を `await for`（または `.listen()`）で購読し、
  // 届いた janCode ごとに fetchItemName(janCode) を呼んで結果（またはエラー）を出力してください。
  // 注意: simulateScanning() を `unawaited` または await せずに開始し、
  //       その直後に `await for (final code in scanner.scans)` で受け取るとイベントが流れます。
  //       （もし先に `await scanner.simulateScanning()` してしまうと close 後に購読することになります！）
  unawaited(scanner.simulateScanning());
  await for (final code in scanner.scans) {
    try {
      final name = await fetchItemName(code);
      print('success - name: $name, code: $code');
    } catch (e) {
      print('failure - code: $code');
    }
  }
}
