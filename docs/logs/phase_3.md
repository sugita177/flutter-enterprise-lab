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

### 2027-01-01 | Phase 3: 純粋な Dart クラスの単体テスト（TDD 実践）

- **学んだ核心（自分の言葉での要約）:**
  - `group`・`setUp`・`test`・`expect` を使い、テスト間の状態汚染を防ぎながら Red → Green のサイクルで `InspectionCart` を実装した。
  - 例外検証（`throwsArgumentError`）では、評価前にクラッシュするのを防ぐため `expect(() => ..., throwsArgumentError)` と無名関数で渡す。
  - 空コレクションに対して `reduce` を使うと `StateError` で落ちるため、初期値を指定できる `fold` を使うべきであることをテストを通じて確認した。
- **ハマったポイント・疑問点:**
  - `add()` 内で `if (null)` の直後に `if (!null)` を並べてしまい初回のみ二重加算されるバグがあったが、`Map.update(..., ifAbsent: ...)` に整理して解決した。
- **設計上の気づき・他言語との対比:**
  - 境界値テスト（7文字 vs 8文字、数量 0 以下）を先に書いておくことで、実装のバグを即座に検知できた。

### 2027-01-01 | Phase 3: 依存性抽象化とテストダブル（Fake / Stub）

- **学んだ核心（自分の言葉での要約）:**
  - 外部 API を `abstract interface class` で抽象化しコンストラクタ注入（DI）することで、本番サーバーや DB に依存せず安全・高速にビジネスロジックをテストできる。
  - 手書きの `FakeInspectionApiClient`（スナップショット記録＋`shouldFail` フラグによるエラー再現）で、正常系・空カート・API 失敗時のカート保持を検証した。
  - 結果型に `sealed class`（`SubmitResult`）を使うことで、取り得る状態と必要なデータだけを型安全に表現できる。
- **ハマったポイント・疑問点:**
  - `cart.clear()` を呼ぶ前に `cart.totalQuantity` を退避して `SubmitSuccess` に渡す順序が重要。
- **設計上の気づき・他言語との対比:**
  - テストダブルを使うことで、500 エラーなどの異常系をいつでも確実に再現でき、サーバー開発と並行して品質を担保できる。

### 2027-01-01 | Phase 3: Widget テストの基礎（`FormDemoScreen` 操作検証）

- **学んだ核心（自分の言葉での要約）:**
  - `testWidgets` と `WidgetTester` を使い、仮想ツリー上で入力（`enterText`）・タップ（`tap`）・`SnackBar` / `AlertDialog` 表示までを高速に自動検証できた。
  - 個別画面のテスト時は `MaterialApp(home: ...)` で包んでテストする必要がある。
  - テストでは `tap` 後に `pump()` / `pumpAndSettle()` を呼ばないと描画フレームが進まず UI 変化を検証できない。
- **ハマったポイント・疑問点:**
  - 登録ボタン・削除確定ボタンの `tap` 直後に `pumpAndSettle()` を書き忘れたため `Found 0 widgets` で失敗したが、フレーム進行の仕組みを理解して解決した。
- **設計上の気づき・他言語との対比:**
  - 要素探索は文言変更に弱い `find.text()` よりも、外に出ない `Key`（`find.byKey()`）の方がテストが壊れにくい。
