import 'package:app/domain/inspection_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InspectionCart', () {
    late InspectionCart cart;

    setUp(() {
      // 各テストごとに新しいインスタンスを生成し、テスト間の状態汚染を防ぐ
      cart = InspectionCart();
    });

    test('初期状態では items が空で totalQuantity が 0 であること', () {
      expect(cart.items, isEmpty);
      expect(cart.totalQuantity, equals(0));
    });

    test('有効な JAN コードを追加すると items と totalQuantity に反映されること', () {
      // cart.add('4901234567890', quantity: 2) を呼び、
      // cart.items['4901234567890'] == 2 と cart.totalQuantity == 2 を検証してください。
      cart.add('4901234567890', quantity: 2);
      expect(cart.items['4901234567890'], equals(2));
      expect(cart.totalQuantity, equals(2));
    });

    test('同じ JAN コードを複数回追加すると数量が合算されること', () {
      // 同じ JAN コードで 2 回 add し、items のキー数は 1 のままで
      // 数量が合算されていることを検証してください。
      cart.add('4901234567891', quantity: 1);
      cart.add('4901234567891', quantity: 1);
      expect(cart.items, hasLength(1));
      expect(cart.items['4901234567891'], equals(2));
    });

    test('不正な JAN コード（空文字や 8 文字未満）は ArgumentError を投げること', () {
      // 無名関数 `() => cart.add(...)` と `throwsArgumentError` を使って検証してください。
      expect(() => cart.add('1234567', quantity: 1), throwsArgumentError);
      expect(() => cart.add('', quantity: 1), throwsArgumentError);
      expect(() => cart.add('        ', quantity: 1), throwsArgumentError);
    });

    test('数量が 0 以下の場合は ArgumentError を投げること', () {
      // quantity: 0 や quantity: -1 で throwsArgumentError になることを検証してください。
      expect(() => cart.add('12345678', quantity: 0), throwsArgumentError);
      expect(() => cart.add('12345678', quantity: -1), throwsArgumentError);
    });

    test('clear() を呼ぶとカートが空になること', () {
      // add したあとに clear() を呼び、items が空・totalQuantity が 0 になることを検証してください。
      cart.add('12345678', quantity: 1);
      cart.clear();
      expect(cart.items, isEmpty);
      expect(cart.totalQuantity, equals(0));
    });
  });
}
