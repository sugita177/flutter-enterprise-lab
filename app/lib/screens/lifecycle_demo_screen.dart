import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Phase 2 - Step 1:
/// StatelessWidget / StatefulWidget のライフサイクルと BuildContext の演習
class LifecycleDemoScreen extends StatefulWidget {
  final String terminalId;

  const LifecycleDemoScreen({super.key, required this.terminalId});

  @override
  State<LifecycleDemoScreen> createState() => _LifecycleDemoScreenState();
}

class _LifecycleDemoScreenState extends State<LifecycleDemoScreen> {
  int _scanCount = 0;
  int _elapsedSeconds = 0;
  Timer? _sessionTimer;

  @override
  void initState() {
    super.initState();
    debugPrint('[Lifecycle] initState が呼ばれました (端末: ${widget.terminalId})');

    // (1): 1秒ごとに _elapsedSeconds を +1 する Timer.periodic を開始してください。
    // ヒント:
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  @override
  void dispose() {
    // (2): 画面破棄時のメモリリークを防ぐため、_sessionTimer?.cancel() を呼んでください。
    debugPrint('[Lifecycle] dispose が呼ばれました (リソース解放)');
    _sessionTimer?.cancel();
    super.dispose();
  }

  void _incrementScan() {
    // (3): setState(() { ... }) を使って _scanCount を 1 増やしてください。
    debugPrint('setState(_scanCount++)が呼ばれました');
    setState(() {
      _scanCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('[Lifecycle] build が呼ばれました (scanCount=$_scanCount)');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Phase 2: ライフサイクル演習'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // StatelessWidget として切り出したヘッダー部品
            _TerminalStatusCard(
              terminalId: widget.terminalId,
              elapsedSeconds: _elapsedSeconds,
            ),
            const SizedBox(height: 24),
            Text(
              'スキャン済み件数',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$_scanCount 件',
              style: Theme.of(context).textTheme.displayMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _incrementScan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('バーコードをスキャン (+1)'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 状態を持たない不変の UI 部品 (StatelessWidget)
class _TerminalStatusCard extends StatelessWidget {
  final String terminalId;
  final int elapsedSeconds;

  const _TerminalStatusCard({
    required this.terminalId,
    required this.elapsedSeconds,
  });

  @override
  Widget build(BuildContext context) {
    // (4): BuildContext を使って親の Theme から色（colorScheme.primaryContainer 等）や
    // 文字スタイル（textTheme.titleSmall 等）を取得し、Card の中に端末IDと稼働秒数を表示してください。
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '端末ID: $terminalId / 稼働: $elapsedSeconds 秒',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
