import 'package:app/screens/form_demo_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormDemoScreen Widget Tests', () {
    testWidgets('初期状態では空メッセージが表示されること', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: FormDemoScreen()));

      // 'スキャンされた商品はありません' が 1 つ表示されていること (findsOneWidget) を検証してください。
      expect(find.text('スキャンされた商品はありません'), findsOneWidget);
    });

    testWidgets('JANコードが空のまま登録するとバリデーションエラーが表示されること', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: FormDemoScreen()));

      // 1. 登録ボタン（find.byIcon(Icons.add_task)）をタップする
      // 2. await tester.pump(); で再描画を待つ
      // 3. 'JANコードを入力してください' が findsOneWidget であることを検証する
      final registerButton = find.byIcon(Icons.add_task);
      await tester.tap(registerButton);
      await tester.pump();
      expect(find.text('JANコードを入力してください'), findsOneWidget);
    });

    testWidgets('有効な入力で登録でき、全削除ダイアログからクリアできること', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: FormDemoScreen()));

      // 1. find.byType(TextFormField).at(0) に '4901234567890' を enterText
      // 2. find.byType(TextFormField).at(1) に '3' を enterText
      // 3. find.byIcon(Icons.add_task) を tap → await tester.pumpAndSettle();
      // 4. '4901234567890'、'x3'、'登録完了'（SnackBar）が findsOneWidget であることを検証
      // 5. find.byIcon(Icons.delete_outline) を tap → await tester.pumpAndSettle();
      // 6. '削除する' を tap → await tester.pumpAndSettle();
      // 7. 'スキャンされた商品はありません' が findsOneWidget に戻ることを検証
      final janCodeField = find.byType(TextFormField).at(0);
      final quantityField = find.byType(TextFormField).at(1);
      final registerButton = find.byIcon(Icons.add_task);
      final deleteButton = find.byIcon(Icons.delete_outline);

      await tester.enterText(janCodeField, '4901234567890');
      await tester.enterText(quantityField, '3');
      await tester.tap(registerButton);
      await tester.pumpAndSettle();
      expect(find.text('4901234567890'), findsOneWidget);
      expect(find.text('x3'), findsOneWidget);
      expect(find.text('登録完了'), findsOneWidget);

      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      final deleteDialogConfirmButton = find.text('削除する');
      await tester.tap(deleteDialogConfirmButton);
      await tester.pumpAndSettle();
      expect(find.text('スキャンされた商品はありません'), findsOneWidget);
    });
  });
}
