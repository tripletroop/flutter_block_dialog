import 'package:block_dialog/block_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('show<String> returns the typed payload of the button', (
    tester,
  ) async {
    final probe = DialogProbe<BlocksResult<String>?>();
    await probe.open(
      tester,
      (context) => BlockDialog.show<String>(
        context,
        rows: [
          BlockRow(
            blocks: [BlockButton(label: 'OK', payload: 'yes')],
          ),
        ],
      ),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(probe.completed, isTrue);
    expect(probe.result?.payload, 'yes');
    expect(probe.result?.dismissedByButton, isTrue);
  });

  testWidgets('show<int> with a String payload drops it instead of crashing', (
    tester,
  ) async {
    final probe = DialogProbe<BlocksResult<int>?>();
    await probe.open(
      tester,
      (context) => BlockDialog.show<int>(
        context,
        rows: [
          BlockRow(
            blocks: [BlockButton(label: 'OK', payload: 'not an int')],
          ),
        ],
      ),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(probe.result?.payload, isNull);
  });

  test('setErrorText(null) clears the text field error', () {
    final field = BlockTextField(blockTag: 'f');
    field.setErrorText('bad');
    expect(field.errorText, 'bad');
    field.setErrorText(null);
    expect(field.errorText, isNull);
    field.dispose();
  });

  testWidgets('typing clears the text field error', (tester) async {
    final controller = BlockDialogController();
    final rows = [
      BlockRow(blocks: [BlockTextField(blockTag: 'f')]),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlockDialog.buildContent(rows: rows, controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.setBlockTextFieldErrorText('f', 'Required');
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'x');
    await tester.pump();
    expect(find.text('Required'), findsNothing);
    controller.dispose();
  });

  test('tristate checkbox can be set back to null', () {
    final checkbox = BlockCheckbox(
      label: 'x',
      tristate: true,
      initialValue: true,
    );
    checkbox.setValue(null);
    expect(checkbox.value, isNull);
  });

  test('button label can be cleared', () {
    final button = BlockButton(label: 'a');
    button.setLabel(null);
    expect(button.label, isNull);
  });

  test('tagged blocks without a value are left out of the results', () {
    final controller = initController([
      BlockRow(blocks: [BlockText('t', blockTag: 'title')]),
      BlockRow(blocks: [BlockSpacer(height: 4, blockTag: 'gap')]),
      BlockRow(
        blocks: [BlockButton(label: 'b', blockTag: 'btn')],
      ),
    ]);
    expect(controller.collectResults().values, isEmpty);
    controller.dispose();
  });

  testWidgets('DialogConfig.borderRadius is used for the block corners', (
    tester,
  ) async {
    final controller = BlockDialogController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlockDialog.buildContent(
            controller: controller,
            config: const DialogConfig(borderRadius: 4),
            rows: [
              BlockRow(blocks: [BlockText('t')]),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = tester.widget<Container>(
      find.ancestor(of: find.text('t'), matching: find.byType(Container)).first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(4));
    controller.dispose();
  });

  testWidgets('a throwing onPressed stops loading and shows the error', (
    tester,
  ) async {
    final probe = DialogProbe<BlocksResult<void>?>();
    await probe.open(
      tester,
      (context) => BlockDialog.show<void>(
        context,
        rows: [
          BlockRow(
            blocks: [
              BlockButton(
                label: 'Save',
                onPressed: (_, _) async => throw StateError('boom'),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Save'), findsOneWidget, reason: 'spinner is gone');
    expect(find.textContaining('boom'), findsOneWidget);
    expect(probe.completed, isFalse, reason: 'dialog stays open');
  });

  test('performButtonTap does nothing while the button is disabled', () async {
    var taps = 0;
    final controller = initController([
      BlockRow(
        blocks: [
          BlockButton(
            label: 'b',
            blockTag: 'b',
            enabled: false,
            closeOnPress: false,
            onPressed: (_, _) => taps++,
          ),
        ],
      ),
    ]);
    await controller.performButtonTap('b');
    expect(taps, 0);
    controller.setBlockButtonEnabled('b', true);
    await controller.performButtonTap('b');
    expect(taps, 1);
    controller.dispose();
  });

  testWidgets('buildContent works without initializing the controller', (
    tester,
  ) async {
    final controller = BlockDialogController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlockDialog.buildContent(
            controller: controller,
            rows: [
              BlockRow(blocks: [BlockTextField(blockTag: 'name')]),
              BlockRow(
                blocks: [
                  BlockButton(
                    label: 'Go',
                    closeOnPress: false,
                    onPressedWithError: (_, _) => 'nope',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.isInitialized, isTrue);
    expect(controller.setBlockTextFieldText('name', 'Ann'), isTrue);
    expect(controller.collectResults().values['name'], 'Ann');

    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.text('nope'), findsOneWidget, reason: 'error banner shown');
    controller.dispose();
  });
}
