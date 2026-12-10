// ignore_for_file: avoid_print
// Phase 1 - Step 3: クラス設計、名前付きコンストラクタ、factory、不変オブジェクト、等値性比較
// 実行コマンド: cd app && dart run bin/phase1_classes.dart

class ScanItem {
  final String janCode;
  final String name;
  final int quantity;

  // (1): const コンストラクタと名前付き引数 (required this.janCode 等) を定義してください。
  // quantity にはデフォルト値 1 を設定してください。
  const ScanItem({
    required this.janCode,
    required this.name,
    this.quantity = 1,
  });

  // (2): 名前付きコンストラクタ `ScanItem.unregistered(String janCode)` を定義してください。
  // name を '未登録商品'、quantity を 1 に初期化する初期化子リスト (: this(...)) を使ってみましょう。
  const ScanItem.unregistered(String janCode)
    : this(janCode: janCode, name: '未登録商品', quantity: 1);

  // (3): factory コンストラクタ `ScanItem.fromJson(Map<String, dynamic> json)` を定義してください。
  // json['janCode'] が null または空文字なら ArgumentError を投げ、
  // name が null なら '名称未設定'、quantity が null なら 1 として ScanItem を返してください。
  factory ScanItem.fromJson(Map<String, dynamic> json) {
    final janCode = json['janCode'];
    if (janCode is! String || janCode.trim().isEmpty) {
      throw ArgumentError('JANコードは必須です。');
    }
    final rawName = json['name'];
    final inputName = rawName is String ? rawName : '名称未設定';

    final rawQuantity = json['quantity'];
    final inputQuantity = rawQuantity is int ? rawQuantity : 1;
    return ScanItem(janCode: janCode, name: inputName, quantity: inputQuantity);
  }

  // (4): 不変性を保ったまま数量などを更新する `copyWith({String? name, int? quantity})` メソッドを定義してください。
  ScanItem copyWith({String? name, int? quantity}) {
    return ScanItem(
      janCode: janCode,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
    );
  }

  // (5): janCode, name, quantity がすべて一致するとき true になるよう
  // `operator ==` と `hashCode`（Object.hash を使用）をオーバーライドしてください。
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanItem &&
          janCode == other.janCode &&
          name == other.name &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(janCode, name, quantity);

  @override
  String toString() =>
      'ScanItem(janCode: $janCode, name: $name, quantity: $quantity)';
}

void main() {
  print('=== 1. const コンストラクタと名前付き引数 ===');
  // (6): const で ScanItem を生成し、出力してください。
  // 例: const item1 = ScanItem(janCode: '4901234567890', name: 'ミネラルウォーター');
  const item1 = ScanItem(janCode: '4901234567890', name: 'ミネラルウォーター');
  print('item1: $item1');

  print('\n=== 2. 名前付きコンストラクタ & factory ===');
  // (7): ScanItem.unregistered と ScanItem.fromJson を使ってインスタンスを生成し出力してください。
  const unregisteredItem = ScanItem.unregistered('5901234567890');
  print('unregisteredItem: $unregisteredItem');

  final json = <String, dynamic>{
    'janCode': '4901234567890',
    'name': '緑茶 500ml',
    'quantity': 2,
  };
  final itemFromJson = ScanItem.fromJson(json);
  print('itemFromJson: $itemFromJson');

  print('\n=== 3. copyWith と不変性 ===');
  // (8): item1 の quantity を 5 に増やした新しいインスタンス item2 を copyWith で作り、
  // 元の item1 が変わっていないことを確認してください。
  final item2 = item1.copyWith(quantity: 5);
  print('item2: $item2');

  print('\n=== 4. 等値性比較 (== と hashCode) ===');
  // (9): 同じ値を持つ別の ScanItem インスタンス（非 const）を 2 つ作り、
  // `a == b` が true に、identical(a, b) が false になることを確認してください。
  final a = ScanItem(janCode: '1234', name: 'sample', quantity: 11);
  final b = ScanItem(janCode: '1234', name: 'sample', quantity: 11);
  print('a == b: ${a == b}');
  print('identical(a, b): ${identical(a, b)}');
}
