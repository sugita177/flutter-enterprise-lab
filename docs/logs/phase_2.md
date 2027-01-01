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

### 2026-12-31 | Phase 2: 画面サイズに依存しない業務レイアウト

- **学んだ核心（自分の言葉での要約）:**
  - `Column` や `Row` は主軸方向に無限の制約を渡すため、中に `ListView.builder` や長いテキストを入れる際は `Expanded` で包んで有限の枠に制限する必要がある。
  - `Expanded` ＋ `TextOverflow.ellipsis`（`maxLines: 1`）の組み合わせで、狭小画面（幅 360px）でも Overflow エラーを防げる。
  - エラー行は色（`errorContainer`）だけでなくアイコン・太字を組み合わせて視認性を高める。
- **ハマったポイント・疑問点:**
  - `Container` の `BoxDecoration`（`color` + `borderRadius`）と `Text` の組み合わせで、数量バッジのようなタグ風パーツを構成できる。
- **設計上の気づき・他言語との対比:**
  - Flutter のレイアウトは「親から制約が降り、子がサイズを決めて返し、親が配置する」という 1 パス設計（CSS Flexbox に近いが、無限制約の扱いが厳格）。

### 2026-12-31 | Phase 2: 業務入力フォームと連続入力制御

- **学んだ核心（自分の言葉での要約）:**
  - `Form` + `GlobalKey<FormState>` + `TextFormField` により、複数項目のバリデーションを一括実行できる。
  - `TextEditingController`（プログラムからのクリア・書き換え）と `FocusNode`（`requestFocus()` による自動フォーカス移動）は OS の IME と連動する命令的操作であり、連続スキャン UI に不可欠。
  - `Controller` / `FocusNode` は `dispose()` で必ず解放する。
  - 連続作業を止めない通知には `SnackBar`、全削除など取り消せない操作の前には `showDialog` (`AlertDialog`) を使い分ける。
- **ハマったポイント・疑問点:**
  - `GlobalKey` は React の `useRef` のように子の `State`（`FormState`）を外から操作するための仕組み。
- **設計上の気づき・他言語との対比:**
  - `validator` は「エラーなら文字列、OK なら `null`」というシンプルな契約。
  - `await showDialog` の後など非同期処理の後に `setState` や `context` を使う際は `mounted` チェックを入れて安全性を高める。

### 2027-01-01 | Phase 2: 画面遷移とルーティング設計（`Navigator` / `go_router`）

- **学んだ核心（自分の言葉での要約）:**
  - `Navigator` はスタック（push / pop）で画面を管理しており、ネストされた `GoRoute` で遷移すると `AppBar` が自動で戻るボタン（`<-`）を表示してくれる。
  - `go_router` の `redirect` と `refreshListenable` を組み合わせることで、認証状態の変化に応じた画面リダイレクトを一元管理できる。
  - URL パラメータ（`state.pathParameters`）は実行時に決まる値のため、`const` コンストラクタには渡せない。
- **ハマったポイント・疑問点:**
  - `const _DetailScreen(terminalId: terminalId)` で `const_with_non_constant_argument` エラーが出たが、実行時変数を受け取るため `const` を外すことで解決した。
- **設計上の気づき・他言語との対比:**
  - 各画面の `initState()` でログインチェックを行うとチェック漏れや保守性低下につながるため、宣言的ルーターの `redirect` で一括ガードするのが安全。
