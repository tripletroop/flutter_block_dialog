import 'package:block_dialog/block_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a dialog with `open` and keeps the future's result.
class DialogProbe<R> {
  Future<R>? future;
  R? result;
  bool completed = false;

  Future<void> open(
    WidgetTester tester,
    Future<R> Function(BuildContext context) open, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  future = open(context)
                    ..then((value) {
                      result = value;
                      completed = true;
                    });
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }
}

/// Initialize [controller] with [rows] without showing a dialog.
BlockDialogController initController(
  List<BlockRow> rows, {
  BlockDialogController? controller,
  DialogConfig config = const DialogConfig(),
}) {
  final c = controller ?? BlockDialogController();
  c.initialize(
    animationController: AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 10),
    ),
    rows: rows,
    textDirection: TextDirection.ltr,
    config: config,
  );
  return c;
}
