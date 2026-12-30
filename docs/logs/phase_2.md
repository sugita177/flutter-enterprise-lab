# Phase 2: Flutter の UI 基礎と業務画面レイアウト

> 全体の目次・記録ルールは [learning_log.md](../../learning_log.md) を参照。

---

### 2026-12-30 | Phase 2: 宣言的 UI・Widget ツリー・ライフサイクル・`BuildContext`

- **学んだ核心（自分の言葉での要約）:**
  - Flutter は HTML タグ・CSS・コンポーネントがすべて `Widget` に統一された宣言的 UI（`UI = f(state)`）である。
  - `StatefulWidget`（不変の props 受け取り側）と `State`（可変の状態保持側）が分離されており、`State` から親の値を参照するときは `widget.<field>` を使う。
  - `{super.key}` は親クラス（`Widget`）のコンストラクタに `key` を転送する省略記法。
  - `initState()` で開始した `Timer` 等のリソースは、メモリリークや `setState() called after dispose()` を防ぐため `dispose()` で必ず `cancel()` する。
  - `BuildContext` を使い `Theme.of(context)` で上位のテーマ設定を参照できる。
- **ハマったポイント・疑問点:**
  - `Text` には `backgroundColor` がなく、カードの背景色は親の `Card(color: ...)` に指定する。
  - Web（Chrome）での反映は `flutter run` をやり直さず、ターミナルで `R`（Hot Restart）を押せば即座に再実行できる。
- **設計上の気づき・他言語との対比:**
  - `build()` は再描画のたびに何度も呼ばれるため、API 通信や `.listen()` の開始を `build()` に書くと重複実行や無限ループになる。
