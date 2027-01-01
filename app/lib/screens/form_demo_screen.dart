import 'package:material_ui/material_ui.dart';

/// Phase 2 - Step 3:
/// 業務入力フォーム (Form / TextFormField)、FocusNode による連続入力制御、
/// SnackBar 通知、AlertDialog 確認ダイアログの演習
class FormDemoScreen extends StatefulWidget {
  const FormDemoScreen({super.key});

  @override
  State<FormDemoScreen> createState() => _FormDemoScreenState();
}

class _FormDemoScreenState extends State<FormDemoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _janController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  final _janFocusNode = FocusNode();
  final _quantityFocusNode = FocusNode();

  final List<({String janCode, int quantity})> _items = [];

  @override
  void dispose() {
    // (1): メモリリークを防ぐため、4つの Controller / FocusNode をすべて .dispose() してください。
    _janController.dispose();
    _quantityController.dispose();
    _janFocusNode.dispose();
    _quantityFocusNode.dispose();
    super.dispose();
  }

  void _submitItem() {
    // (2): _formKey.currentState?.validate() でバリデーションを実行し、
    // 成功時（true）のみ以下を行ってください：
    // 1. _items に (janCode: ..., quantity: ...) を追加（setState 内）
    // 2. _janController.clear() と _quantityController.text = '1' で入力欄を初期化
    // 3. _janFocusNode.requestFocus() で JAN コード欄へフォーカスを自動戻し
    // 4. ScaffoldMessenger.of(context).showSnackBar(...) で登録完了を通知
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _items.add((
          janCode: _janController.text.trim(),
          quantity: int.parse(_quantityController.text.trim()),
        ));
      });
      _janController.clear();
      _quantityController.text = '1';
      _janFocusNode.requestFocus();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('登録完了')));
    }
  }

  Future<void> _confirmClearAll() async {
    if (_items.isEmpty) return;

    // (3): showDialog<bool>(...) で AlertDialog を表示し、
    // 「キャンセル(false)」または「全削除(true)」を選べるようにしてください。
    // 戻り値が true の場合のみ、setState で _items.clear() を行います。
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('登録済みの検品データをすべて削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除する'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _items.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('連続スキャン入力フォーム'),
        actions: [
          IconButton(
            onPressed: _confirmClearAll,
            icon: const Icon(Icons.delete_outline),
            tooltip: '全件クリア',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _janController,
                    focusNode: _janFocusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'JANコード (8桁以上)',
                      prefixIcon: Icon(Icons.qr_code_scanner),
                      border: OutlineInputBorder(),
                    ),
                    // (4): validator を実装してください。
                    // 空文字または 8 文字未満ならエラーメッセージ文字列を返し、問題なければ null を返します。
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'JANコードを入力してください';
                      }
                      // 8文字未満の場合のチェックも追加する
                      if (trimmed.length < 8) {
                        return 'JANコードは8文字以上になります';
                      }
                      return null; // 問題なければ null を返す！
                    },
                    onFieldSubmitted: (_) {
                      // (5): JANコード入力後に Enter が押されたら、
                      // _quantityFocusNode.requestFocus() で数量欄へ自動移動してください。
                      _quantityFocusNode.requestFocus();
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantityController,
                    focusNode: _quantityFocusNode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: '数量',
                      prefixIcon: Icon(Icons.numbers),
                      border: OutlineInputBorder(),
                    ),
                    // (6): validator を実装してください。
                    // int.tryParse(value ?? '') で数値変換し、null または 1 未満ならエラーメッセージを返します。
                    validator: (value) {
                      final qty = int.tryParse(value?.trim() ?? '');
                      // qty == null または qty < 1 ならエラーメッセージを返す
                      if (qty == null || qty < 1) {
                        return '数量は1以上の値を入力してください';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _submitItem(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _submitItem,
                      icon: const Icon(Icons.add_task),
                      label: const Text('登録して次のスキャンへ'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('スキャンされた商品はありません'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),
                          title: Text(item.janCode),
                          trailing: Text(
                            'x${item.quantity}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
