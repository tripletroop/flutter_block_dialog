import 'package:block_dialog/block_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Pumps [rows] as embedded content and returns the controller.
Future<BlockDialogController> pumpRows(
  WidgetTester tester,
  List<BlockRow> rows,
) async {
  final controller = BlockDialogController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BlockDialog.buildContent(controller: controller, rows: rows),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

class _Counter extends BlockCustomController {
  int count = 0;

  void increment() {
    count++;
    notifyListeners();
  }

  @override
  int buildResult() => count;

  @override
  String? validate() => count == 0 ? 'Tap at least once' : null;
}

void main() {
  group('BlockDropdown', () {
    testWidgets('user selection updates the value and calls onChanged', (
      tester,
    ) async {
      String? changed;
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockDropdown<String>(
              blockTag: 'fruit',
              options: const ['Apple', 'Pear'],
              hintText: 'Pick',
              title: 'Fruit',
              onChanged: (value, _) => changed = value,
            ),
          ],
        ),
      ]);
      expect(find.text('Fruit'), findsOneWidget);
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pear').last);
      await tester.pumpAndSettle();
      expect(changed, 'Pear');
      expect(controller.collectResults().values['fruit'], 'Pear');
    });

    test('controller setters work without explicit type arguments', () {
      final controller = initController([
        BlockRow(
          blocks: [
            BlockDropdown<String>(
              blockTag: 'd',
              options: const ['a', 'b'],
              initialValue: 'a',
            ),
          ],
        ),
      ]);
      expect(controller.setBlockDropdownValue('d', null), isTrue);
      expect(
        controller.block<BlockDropdown<String>>('d')!.selectedValue,
        isNull,
      );
      expect(controller.setBlockDropdownOptionEnabled('d', 'b', false), isTrue);
      expect(controller.setBlockDropdownValue('d', 'b'), isFalse);
      expect(controller.setBlockDropdownValue('d', 42), isFalse);
      expect(controller.setBlockDropdownTitle('d', 'T'), isTrue);
      controller.dispose();
    });
  });

  group('BlockTextField', () {
    testWidgets('focus works without a focusNode; read-only and enabled', (
      tester,
    ) async {
      final controller = await pumpRows(tester, [
        BlockRow(blocks: [BlockTextField(blockTag: 'f')]),
      ]);
      controller.focusBlockTextField('f');
      await tester.pump();
      final field = controller.block<BlockTextField>('f')!;
      expect(field.effectiveFocusNode.hasFocus, isTrue);
      controller.unfocusBlockTextField('f');
      await tester.pump();
      expect(field.effectiveFocusNode.hasFocus, isFalse);

      controller.setBlockTextFieldReadOnly('f', true);
      controller.setBlockTextFieldEnabled('f', false);
      await tester.pump();
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.readOnly, isTrue);
      expect(textField.enabled, isFalse);

      controller.setBlockTextFieldText('f', 'ab');
      controller.appendBlockTextFieldText('f', 'c');
      expect(field.text, 'abc');
      controller.clearBlockTextField('f');
      expect(field.text, isEmpty);
    });

    testWidgets('a custom decoration keeps the hint and the runtime error', (
      tester,
    ) async {
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockTextField(
              blockTag: 'f',
              hintText: 'Hint',
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ],
        ),
      ]);
      controller.setBlockTextFieldErrorText('f', 'Oops');
      await tester.pump();
      final decoration = tester
          .widget<TextField>(find.byType(TextField))
          .decoration!;
      expect(decoration.hintText, 'Hint');
      expect(decoration.errorText, 'Oops');
      expect(decoration.border, isA<OutlineInputBorder>());
    });
  });

  group('BlockCustom', () {
    testWidgets('controller state, result and validation', (tester) async {
      final counter = _Counter();
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockCustom<_Counter>(
              blockTag: 'count',
              blockController: counter,
              builder: (context, dialog, c, _) => TextButton(
                onPressed: c!.increment,
                child: Text('count ${c.count}'),
              ),
            ),
          ],
        ),
      ]);
      expect(controller.validate(showError: false), isFalse);
      await tester.tap(find.text('count 0'));
      await tester.pump();
      expect(find.text('count 1'), findsOneWidget);
      expect(controller.getBlockCustomController<_Counter>('count'), counter);
      expect(controller.collectResults().values['count'], 1);
      expect(controller.validate(), isTrue);
    });
  });

  group('new blocks', () {
    testWidgets('BlockSwitch toggles and reports its value', (tester) async {
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [BlockSwitch(blockTag: 's', label: 'Wi-Fi')],
        ),
      ]);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(controller.collectResults().values['s'], isTrue);
      controller.block<BlockSwitch>('s')!.setEnabled(false);
      await tester.pump();
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(controller.collectResults().values['s'], isTrue);
    });

    testWidgets('BlockSlider clamps and reports its value', (tester) async {
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockSlider(blockTag: 'v', min: 0, max: 10, initialValue: 5),
          ],
        ),
      ]);
      expect(find.text('5'), findsOneWidget);
      controller.block<BlockSlider>('v')!.setValue(42);
      await tester.pump();
      expect(controller.collectResults().values['v'], 10);
    });

    testWidgets('BlockChips selection by tap', (tester) async {
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockChips<String>(blockTag: 'c', options: const ['x', 'y']),
          ],
        ),
      ]);
      await tester.tap(find.text('y'));
      await tester.pump();
      expect(controller.collectResults().values['c'], ['y']);
    });

    testWidgets('BlockDatePicker picks a date', (tester) async {
      final controller = await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockDatePicker(
              blockTag: 'd',
              hintText: 'When?',
              firstDate: DateTime(2026, 1, 1),
              lastDate: DateTime(2026, 12, 31),
              initialValue: DateTime(2026, 6, 10),
              isRequired: true,
            ),
          ],
        ),
      ]);
      expect(controller.validate(showError: false), isTrue);
      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(controller.collectResults().values['d'], DateTime(2026, 6, 15));

      controller.block<BlockDatePicker>('d')!.setValue(null);
      expect(controller.validate(showError: false), isFalse);
    });

    testWidgets('BlockTimePicker formats its value', (tester) async {
      await pumpRows(tester, [
        BlockRow(
          blocks: [
            BlockTimePicker(
              blockTag: 't',
              initialValue: const TimeOfDay(hour: 9, minute: 30),
            ),
          ],
        ),
      ]);
      expect(find.text('9:30 AM'), findsOneWidget);
    });

    testWidgets('BlockProgress and BlockIcon render and update', (
      tester,
    ) async {
      final controller = await pumpRows(tester, [
        BlockRow(blocks: [BlockIcon(Icons.check, semanticLabel: 'Done')]),
        BlockRow(blocks: [BlockProgress(blockTag: 'p', value: 0.2)]),
      ]);
      expect(find.byIcon(Icons.check), findsOneWidget);
      controller.block<BlockProgress>('p')!
        ..setProgress(0.8)
        ..setLabel('Uploading');
      await tester.pump();
      expect(find.text('Uploading'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.8);
    });
  });
}
