import 'package:block_dialog/src/animations/block_animation/block_animation.dart';
import 'package:block_dialog/src/animations/block_animation_utils.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:material_ui/material_ui.dart';

/// Scale + fade with a small upward lift. The default animation.
class ScaleBlockAnimation extends BlockAnimation {
  final double _lift;

  /// Create the animation. [lift] is the starting vertical offset.
  const ScaleBlockAnimation({double? lift}) : _lift = lift ?? 12;

  double _scaleFor(BlockPosition pos) {
    switch (pos) {
      case BlockPosition.middle:
      case BlockPosition.full:
        return 0.12;
      default:
        return 0.25;
    }
  }

  @override
  Widget build({
    required Widget child,
    required BlockPosition position,
    required Animation<double> animation,
  }) {
    final startScale = _scaleFor(position);

    final scaleTween = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: startScale,
          end: 1.04,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.04,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30,
      ),
    ]);

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        final t = BlockAnimationUtils.directionalCurve(
          animation,
          forward: Curves.linear, // the TweenSequence below already eases it
          reverse: Curves.easeInCubic,
        );
        return Opacity(
          opacity: BlockAnimationUtils.fadeFor(animation),
          child: Transform.scale(
            scale: scaleTween.transform(t),
            child: Transform.translate(
              offset: Offset(0, _lift * (1 - t)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
