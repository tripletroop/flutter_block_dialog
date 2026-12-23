import 'package:block_dialog/block_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _animations = <String, BlockAnimation>{
  'scale': BlockAnimation.scale,
  'slide': BlockAnimation.slide(),
  'elastic': BlockAnimation.elastic,
  'depth': BlockAnimation.depth,
  'cinematic': BlockAnimation.cinematic(),
  'expandFromCorner': BlockAnimation.expandFromCorner(),
};

Future<AnimationController> _pump(
  WidgetTester tester,
  BlockAnimation animation, {
  bool reduceMotion = false,
}) async {
  final controller = AnimationController(
    vsync: const TestVSync(),
    duration: const Duration(milliseconds: 100),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Center(
          child: animation.build(
            child: const SizedBox(key: Key('child'), width: 10, height: 10),
            position: BlockPosition.topLeft,
            animation: controller,
          ),
        ),
      ),
    ),
  );
  return controller;
}

double _opacity(WidgetTester tester) {
  final opacity = tester.widget<Opacity>(
    find
        .ancestor(
          of: find.byKey(const Key('child')),
          matching: find.byType(Opacity),
        )
        .first,
  );
  return opacity.opacity;
}

void main() {
  for (final entry in _animations.entries) {
    testWidgets('${entry.key}: invisible at 0, opaque at 1, valid midway', (
      tester,
    ) async {
      final controller = await _pump(tester, entry.value);
      expect(_opacity(tester), 0);

      controller.value = 0.5;
      await tester.pump();
      expect(_opacity(tester), inInclusiveRange(0.0, 1.0));

      controller.value = 1;
      await tester.pump();
      expect(_opacity(tester), 1);
      expect(tester.takeException(), isNull);

      controller.reverse(from: 1);
      await tester.pump(const Duration(milliseconds: 35));
      expect(_opacity(tester), inInclusiveRange(0.0, 1.0));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('reduced motion: blocks only fade, and shake is skipped', (
    tester,
  ) async {
    final controller = BlockDialogController();
    final text = BlockText('hello');
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: BlockDialog.buildContent(
              controller: controller,
              config: const DialogConfig(blockAnimation: ScaleBlockAnimation()),
              rows: [
                BlockRow(blocks: [text]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FadeTransition), findsWidgets);
    expect(
      find.ancestor(of: find.text('hello'), matching: find.byType(Opacity)),
      findsNothing,
      reason: 'the motion animations use Opacity; reduced motion fades',
    );

    text.shake();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    controller.dispose();
  });
}
