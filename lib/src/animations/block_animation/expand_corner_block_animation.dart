import 'package:block_dialog/src/animations/block_animation/block_animation.dart';
import 'package:block_dialog/src/animations/block_animation_utils.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:material_ui/material_ui.dart';

/// Expands from the corner aligned to the block position.
class ExpandCornerBlockAnimation extends BlockAnimation {
  /// Scale blocks start from.
  final double startScale;

  /// How far past full size blocks grow before settling.
  final double overshoot;

  /// Create the animation.
  const ExpandCornerBlockAnimation({double? startScale, double? overshoot})
    : startScale = startScale ?? 0.1,
      overshoot = overshoot ?? 0.04;

  Alignment _alignmentForPosition(BlockPosition position) {
    switch (position) {
      case BlockPosition.topLeft:
        return Alignment.topLeft;
      case BlockPosition.top:
        return Alignment.topCenter;
      case BlockPosition.topRight:
        return Alignment.topRight;
      case BlockPosition.middleLeft:
        return Alignment.centerLeft;
      case BlockPosition.middle:
        return Alignment.center;
      case BlockPosition.middleRight:
        return Alignment.centerRight;
      case BlockPosition.bottomLeft:
        return Alignment.bottomLeft;
      case BlockPosition.bottom:
        return Alignment.bottomCenter;
      case BlockPosition.bottomRight:
        return Alignment.bottomRight;
      case BlockPosition.full:
        return Alignment.center;
    }
  }

  @override
  Widget build({
    required Widget child,
    required BlockPosition position,
    required Animation<double> animation,
  }) {
    final scaleTween = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: startScale,
          end: 1 + overshoot,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1 + overshoot,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30,
      ),
    ]);

    final alignment = _alignmentForPosition(position);

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        final t = BlockAnimationUtils.directionalCurve(animation);
        return Opacity(
          opacity: BlockAnimationUtils.fadeFor(animation),
          child: Transform.scale(
            alignment: alignment,
            scale: scaleTween.transform(t),
            child: child,
          ),
        );
      },
    );
  }
}
