import 'package:block_dialog_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('form validates, collects values and closes', (tester) async {
    await tester.pumpWidget(const BlockDialogExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('User Form Dialog'));
    await tester.pumpAndSettle();

    // Submitting empty fields shows the validation error and stays open.
    await tester.tap(find.text('Log In').last);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email'), findsWidgets);

    await tester.enterText(find.byType(TextField).at(0), 'sara@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.ensureVisible(find.text('Remember me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log In').last);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.textContaining('Email: sara@example.com'), findsOneWidget);
    expect(find.textContaining('Remember me: true'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('confirm preset returns true', (tester) async {
    await tester.pumpWidget(const BlockDialogExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm (preset)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Confirmed: true'), findsOneWidget);
  });
}
