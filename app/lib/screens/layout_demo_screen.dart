import 'package:material_ui/material_ui.dart';

/// 検品履歴のモデル（不変オブジェクト）
class InspectionRecord {
  final String janCode;
  final String itemName;
  final int quantity;
  final bool hasError;

  const InspectionRecord({
    required this.janCode,
    required this.itemName,
    required this.quantity,
    this.hasError = false,
  });
}

/// Phase 2 - Step 2:
/// 画面サイズに依存しない業務レイアウト (Column / Row / Expanded / ListView.builder)
class LayoutDemoScreen extends StatelessWidget {
  const LayoutDemoScreen({super.key});

  // 狭いハンディ端末画面でのスクロールと溢れ対策を確認するためのダミーデータ（25件）
  List<InspectionRecord> get _dummyRecords => List.generate(
    25,
    (index) => InspectionRecord(
      janCode: '4901234567${(800 + index).toString().padLeft(3, '0')}',
      itemName: index % 4 == 0
          ? '【要確認】非常に長い商品名が入る業務用冷凍食品パック 500g×12袋入'
          : '定番飲料水 500ml ケース #${index + 1}',
      quantity: (index % 5) + 1,
      hasError: index % 4 == 0,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final records = _dummyRecords;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('入庫検品リスト (業務レイアウト)'),
      ),
      body: Column(
        children: [
          // 1. 上部サマリーヘッダー（固定表示）
          Padding(
            padding: const EdgeInsets.all(12),
            child: _SummaryBanner(totalCount: records.length),
          ),

          // 2. 中央：スクロール可能な検品履歴リスト
          // (1): Column の残り高さをすべて使って ListView.builder を表示するため、
          // Expanded で包んで ListView.builder を実装してください。
          // ※ Expanded で包まずに直接 ListView.builder を置くとレイアウトエラーになります！
          Expanded(
            child: ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) =>
                  _RecordRow(record: records[index]),
            ),
          ),

          // 3. 下部：確定ボタン（常に画面下に固定、手袋でも押しやすい高さ 52px 以上）
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('検品データを確定送信'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  final int totalCount;

  const _SummaryBanner({required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      // (2): Row を使って左側に「作業中: 入庫検品」、右側に「全 $totalCount 件」を配置してください。
      // ヒント: mainAxisAlignment: MainAxisAlignment.spaceBetween を使うか、左の Text を Expanded で包みます。
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左側の '作業中: 入庫検品'（Expanded で包むと超狭小画面でも安全です）
          const Expanded(child: Text('作業中: 入庫検品')),
          // 右側の '全 $totalCount 件'（style: theme.textTheme.titleSmall 等）
          Text('全 $totalCount 件', style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  final InspectionRecord record;

  const _RecordRow({required this.record});

  @override
  Widget build(BuildContext context) {
    // Row の中で「アイコン」「商品情報(商品名+JANコード)」「数量バッジ」を横並びにし、
    // 狭い画面幅（360px）でも長い商品名が右にはみ出さない（Overflow しない）ように実装してください。
    //
    // ヒント:
    // - 商品情報の Column を `Expanded` で包むと、残りの横幅に自動で収まります！
    // - Text に `overflow: TextOverflow.ellipsis, maxLines: 1` を付けると「...」で省略できます。
    // - `record.hasError` が true のときは赤いエラーアイコンや背景色で視認性を上げましょう。
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      // hasError が true のときは背景色を変えて視認性を上げる
      color: record.hasError ? theme.colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // 1. 左：状態アイコン（hasError に応じてアイコンと色を切替）
            Icon(
              record.hasError
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_outline,
              color: record.hasError ? theme.colorScheme.error : Colors.green,
              size: 28,
            ),
            const SizedBox(width: 12),

            // 2. 中央：商品名 + JANコード（★ここを Expanded で包むのが肝！）
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // 収まらない分は「...」で省略
                  ),
                  Text(record.janCode),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // 3. 右：数量バッジ（例: 'x${record.quantity}' を太字等で表示）
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'x${record.quantity}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
