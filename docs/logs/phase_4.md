# Phase 4: 状態管理とエンタープライズ・アーキテクチャ

> 全体の目次・記録ルールは [learning_log.md](../../learning_log.md) を参照。

---

### 2027-01-01 | Phase 4: 標準状態管理（`setState` / `ChangeNotifier` / `InheritedWidget`）と限界

- **学んだ核心（自分の言葉での要約）:**
  - `setState()` は画面ローカルな状態管理には適するが、複数画面で共有するとコンストラクタのバケツリレー（Prop Drilling）が起き、保守性・テスト容易性・再描画パフォーマンスが低下する。
  - `InheritedWidget`（`Theme.of(context)` 等の仕組み）や `ChangeNotifier` は標準機能として存在するが、ボイラープレートや `BuildContext` 依存・DI の煩雑さという限界がある。
- **ハマったポイント・疑問点:**
  - （特になし）
- **設計上の気づき・他言語との対比:**
  - React のローカル `useState` とグローバル状態管理（Redux / Zustand / Context）の使い分けと同じ構造であり、だからこそ Riverpod や BLoC を使う理由が明確になった。

### 2027-01-03 | Phase 4: 状態管理ライブラリ（Riverpod / BLoC 比較と実践）

- **学んだ核心（自分の言葉での要約）:**
  - Riverpod は「コンパイル安全な DI コンテナ + リアクティブ状態管理」であり、`ProviderContainer(overrides: [...])` を使うことで UI を起動せずに Fake API へ差し替えて高速に単体テストできる。
  - 状態（`InspectionState`）を不変クラスとし、更新時は `Map<String, int>.from(state.items)` でコピーしてから `Map.unmodifiable(...)` で戻す必要がある。
  - BLoC は「UI → Event → BLoC → State」の厳格な単方向ストリームであり、操作履歴の監査・トレース要件に強い。
- **ハマったポイント・疑問点:**
  - `copyWith` で `clearMessages: true` と `errorMessage` を同時指定した際にメッセージが消える仕様に気づき、`errorMessage ?? (clearMessages ? null : this.errorMessage)` に修正して解決した。
- **設計上の気づき・他言語との対比:**
  - `Notifier` 層に状態遷移と非同期処理を集約し、外部通信を `Provider` 経由で注入する設計により、UI テストとロジックテストを完全に分離できる。
