# Phase 3: テストの基礎学習（テスト実践前の必須ステップ）

> 全体の目次・記録ルールは [learning_log.md](../../learning_log.md) を参照。

---

### 2027-01-01 | Phase 3: `flutter_test` の仕組みとテスト基盤確認

- **学んだ核心（自分の言葉での要約）:**
  - `flutter_test` は `package:test` と Widget テストエンジンを統合したフレームワークで、`test/` 配下の `*_test.dart` を自動検出して実行する。
  - Chrome や実機を起動せずとも、仮想ツリー上で画面の描画・リダイレクト結果を高速に自動検証できる。
  - `flutter test --coverage` で `coverage/lcov.info` を生成でき、`.gitignore` により `coverage/` が除外されることも確認した。
- **ハマったポイント・疑問点:**
  - `main.dart` を `RoutingDemoApp` に変更した際、古い `MyApp` を参照していた `widget_test.dart` がコンパイルエラーになった。
- **設計上の気づき・他言語との対比:**
  - 本体コード変更時にテストも追従させ、CI で常に `flutter test` を回すことでリグレッションを早期検知できる。
