import 'package:block_dialog/block_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  group('validation', () {
    testWidgets('validateBlocks stops the tap and shows the first error', (
      tester,
    ) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      var pressed = false;
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          rows: [
            BlockRow(
              blocks: [
                BlockTextField(
                  blockTag: 'email',
                  validator: (v) => v.contains('@') ? null : 'Invalid email',
                ),
              ],
            ),
            BlockRow(
              blocks: [
                BlockDropdown<String>(
                  blockTag: 'plan',
                  options: const ['a', 'b'],
                  isRequired: true,
                  requiredMessage: 'Pick a plan',
                ),
              ],
            ),
            BlockRow(
              blocks: [
                BlockButton(
                  label: 'Send',
                  validateBlocks: true,
                  onPressed: (_, _) => pressed = true,
                ),
              ],
            ),
          ],
        ),
      );

      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(pressed, isFalse);
      // Shown under the field and in the banner.
      expect(find.text('Invalid email'), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), 'a@b.c');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.text('Pick a plan'), findsOneWidget);
      expect(pressed, isFalse);
    });

    test('controller.validate skips hidden blocks', () {
      final controller = initController([
        BlockRow(
          blocks: [
            BlockCheckbox(
              blockTag: 'terms',
              label: 'Terms',
              isRequired: true,
              visible: false,
            ),
          ],
        ),
      ]);
      expect(controller.validate(), isTrue);
      controller.setBlockVisible('terms', true);
      expect(controller.validate(), isFalse);
      expect(controller.errorMessage, contains('Terms'));
      controller.dispose();
    });

    test('BlockChips enforces minSelected and maxSelected', () {
      final chips = BlockChips<int>(
        options: const [1, 2, 3],
        minSelected: 1,
        maxSelected: 2,
      );
      expect(chips.validate(), isNotNull);
      expect(chips.toggle(1), isTrue);
      expect(chips.toggle(3), isTrue);
      expect(chips.toggle(2), isFalse, reason: 'max reached');
      expect(chips.readValue(), [1, 3]);
      expect(chips.validate(), isNull);
    });
  });

  group('visibility', () {
    testWidgets('hidden blocks take no space and are left out of results', (
      tester,
    ) async {
      final controller = BlockDialogController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlockDialog.buildContent(
              controller: controller,
              rows: [
                BlockRow(blocks: [BlockText('visible')]),
                BlockRow(
                  blocks: [
                    BlockTextField(
                      blockTag: 'other',
                      initialText: 'x',
                      visible: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(controller.collectResults().values, isEmpty);

      controller.setBlockVisible('other', true);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(controller.collectResults().values['other'], 'x');
      controller.dispose();
    });
  });

  group('closing', () {
    testWidgets('controller.close returns programmatic with values', (
      tester,
    ) async {
      final probe = DialogProbe<BlocksResult<String>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<String>(
          context,
          rows: [
            BlockRow(
              blocks: [
                BlockSwitch(blockTag: 'on', label: 'On', initialValue: true),
              ],
            ),
            BlockRow(
              blocks: [
                BlockButton(
                  label: 'Done',
                  closeOnPress: false,
                  onPressed: (_, c) => c.close('bye'),
                ),
              ],
            ),
          ],
        ),
      );
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(probe.result?.dismissReason, DismissReason.programmatic);
      expect(probe.result?.payload, 'bye');
      expect(probe.result?.values['on'], isTrue);
    });

    testWidgets('Escape cancels the dialog', (tester) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          rows: [
            BlockRow(blocks: [BlockText('Hi')]),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(probe.result?.dismissReason, DismissReason.canceled);
    });

    testWidgets('the system back button cancels the dialog', (tester) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          rows: [
            BlockRow(blocks: [BlockText('Hi')]),
          ],
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(probe.result?.dismissedByCancel, isTrue);
    });

    testWidgets('taps between blocks do not dismiss the dialog', (
      tester,
    ) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          config: const DialogConfig(blocksSpacing: 20),
          rows: [
            BlockRow(blocks: [BlockText('A')]),
            BlockRow(blocks: [BlockText('B')]),
          ],
        ),
      );
      final a = tester.getRect(find.text('A'));
      final b = tester.getRect(find.text('B'));
      await tester.tapAt(Offset(a.center.dx, (a.bottom + b.top) / 2));
      await tester.pumpAndSettle();
      expect(probe.completed, isFalse);
    });

    testWidgets('a non-dismissible barrier ignores taps', (tester) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          barrierDismissible: false,
          rows: [
            BlockRow(blocks: [BlockText('Hi')]),
          ],
        ),
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(probe.completed, isFalse);
    });

    testWidgets('Enter triggers the positive button', (tester) async {
      final probe = DialogProbe<BlocksResult<String>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<String>(
          context,
          rows: [
            BlockRow(
              blocks: [
                BlockButton(label: 'No', payload: 'no'),
                BlockButton(label: 'Yes', payload: 'yes', isPositive: true),
              ],
            ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(probe.result?.payload, 'yes');
    });
  });

  group('errors', () {
    testWidgets(
      'onPressedWithError keeps the dialog open; errorBuilder is used',
      (tester) async {
        final probe = DialogProbe<BlocksResult<void>?>();
        await probe.open(
          tester,
          (context) => BlockDialog.show<void>(
            context,
            errorBuilder: (message, hide, width) =>
                TextButton(onPressed: hide, child: Text('custom: $message')),
            rows: [
              BlockRow(
                blocks: [
                  BlockButton(label: 'Go', onPressedWithError: (_, _) => 'bad'),
                ],
              ),
            ],
          ),
        );
        await tester.tap(find.text('Go'));
        await tester.pumpAndSettle();
        expect(find.text('custom: bad'), findsOneWidget);
        expect(probe.completed, isFalse);

        await tester.tap(find.text('custom: bad'));
        await tester.pumpAndSettle();
        expect(find.text('custom: bad'), findsNothing);
      },
    );
  });

  group('steps', () {
    testWidgets('replaceRows swaps rows and keeps earlier values', (
      tester,
    ) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          rows: [
            BlockRow(
              blocks: [BlockTextField(blockTag: 'name', initialText: 'Ann')],
            ),
            BlockRow(
              blocks: [
                BlockButton(
                  label: 'Next',
                  closeOnPress: false,
                  onPressed: (_, c) => c.replaceRows([
                    BlockRow(
                      blocks: [
                        BlockCheckbox(
                          blockTag: 'news',
                          label: 'News',
                          initialValue: true,
                        ),
                      ],
                    ),
                    BlockRow(blocks: [BlockButton(label: 'Finish')]),
                  ]),
                ),
              ],
            ),
          ],
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('News'), findsOneWidget);

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(probe.result?.values, {'name': 'Ann', 'news': true});
    });
  });

  group('presets', () {
    testWidgets('confirm returns true only for the confirm button', (
      tester,
    ) async {
      final probe = DialogProbe<bool>();
      await probe.open(
        tester,
        (context) => BlockDialog.confirm(
          context,
          message: 'Delete?',
          confirmLabel: 'Delete',
          isDestructive: true,
        ),
      );
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(probe.result, isTrue);

      final cancelProbe = DialogProbe<bool>();
      await cancelProbe.open(
        tester,
        (context) => BlockDialog.confirm(context, message: 'Delete?'),
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(cancelProbe.result, isFalse);
    });

    testWidgets('prompt returns the text and runs the validator', (
      tester,
    ) async {
      final probe = DialogProbe<String?>();
      await probe.open(
        tester,
        (context) => BlockDialog.prompt(
          context,
          title: 'Name',
          validator: (v) => v.isEmpty ? 'Required' : null,
        ),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(probe.completed, isFalse);
      expect(find.text('Required'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Sam');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(probe.result, 'Sam');
    });

    testWidgets('alert completes when its button is pressed', (tester) async {
      final probe = DialogProbe<void>();
      await probe.open(
        tester,
        (context) => BlockDialog.alert(context, message: 'Saved'),
      );
      expect(find.text('Saved'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(probe.completed, isTrue);
    });

    testWidgets('showSheet places the dialog at the bottom', (tester) async {
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.showSheet<void>(
          context,
          rows: [
            BlockRow(blocks: [BlockText('Sheet')]),
          ],
        ),
      );
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getCenter(find.text('Sheet')).dy,
        greaterThan(screenHeight / 2),
      );
    });
  });

  group('accessibility', () {
    testWidgets('buttons are announced as buttons; the barrier can dismiss', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(
          context,
          rows: [
            BlockRow(blocks: [BlockText('Title', isDialogTitle: true)]),
            BlockRow(blocks: [BlockButton(label: 'OK')]),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.text('OK')),
        isSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          label: 'OK',
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      handle.dispose();
    });
  });

  group('theming', () {
    testWidgets('dark theme gets colors from the color scheme by default', (
      tester,
    ) async {
      final theme = ThemeData(brightness: Brightness.dark);
      late DialogConfig resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              resolved = DialogConfig.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved.backgroundColor, theme.colorScheme.surfaceContainerHigh);
    });

    testWidgets('BlockDialogTheme sets the config app-wide', (tester) async {
      const config = DialogConfig(borderRadius: 3);
      late DialogConfig resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [BlockDialogTheme(config)]),
          home: Builder(
            builder: (context) {
              resolved = DialogConfig.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, config);
    });

    test('DialogConfig equality and clearing copyWith', () {
      const a = DialogConfig(width: 300);
      expect(a, const DialogConfig(width: 300));
      expect(a.copyWith(clearWidth: true).width, isNull);
      expect(a.resolveWidth(1000), 300);
      expect(const DialogConfig().resolveWidth(2000), 560);
      expect(const DialogConfig().resolveWidth(400), 320);
    });
  });

  group('lifecycle', () {
    testWidgets('blocks are disposed with the dialog and cannot be reused', (
      tester,
    ) async {
      final rows = [
        BlockRow(blocks: [BlockButton(label: 'OK')]),
      ];
      final probe = DialogProbe<BlocksResult<void>?>();
      await probe.open(
        tester,
        (context) => BlockDialog.show<void>(context, rows: rows),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(rows.single.blocks.single.isDisposed, isTrue);

      expect(() => initController(rows), throwsA(isA<FlutterError>()));
    });
  });

  group('RTL', () {
    testWidgets('the first block of a row is on the right in RTL', (
      tester,
    ) async {
      final controller = BlockDialogController();
      final first = BlockText('first');
      final second = BlockText('second');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlockDialog.buildContent(
              controller: controller,
              config: const DialogConfig(textDirection: TextDirection.rtl),
              rows: [
                BlockRow(blocks: [first, second]),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(first.blockPosition, BlockPosition.topRight);
      expect(second.blockPosition, BlockPosition.topLeft);
      expect(
        tester.getCenter(find.text('first')).dx,
        greaterThan(tester.getCenter(find.text('second')).dx),
      );
      controller.dispose();
    });
  });
}
