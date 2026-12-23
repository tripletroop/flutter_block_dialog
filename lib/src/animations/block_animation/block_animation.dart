import 'package:block_dialog/src/animations/block_animation/depth_parallax_block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/elastic_block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/scale_block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/slide_block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/cinematic_block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/expand_corner_block_animation.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:material_ui/material_ui.dart';

/// Base class for block entrance/exit animations.
///
/// Extend it and implement [build] to write your own animation. The
/// [Animation] goes from 0 (hidden) to 1 (shown) on entrance and back on
/// exit; use the block [BlockPosition] to pick a direction.
abstract class BlockAnimation {
  /// Const constructor for subclasses.
  const BlockAnimation();

  /// Build the animated widget based on [position] and [animation] progress.
  Widget build({
    required Widget child,
    required BlockPosition position,
    required Animation<double> animation,
  });

  /// Slide + fade with optional distance tuning.
  static SlideBlockAnimation slide({
    double? baseDistance,
    double? distanceMultiplier,
  }) {
    return SlideBlockAnimation(
      baseDistance: baseDistance,
      distanceMultiplier: distanceMultiplier,
    );
  }

  /// Scale + fade animation.
  static ScaleBlockAnimation get scale => const ScaleBlockAnimation();

  /// Elastic slide animation.
  static ElasticSlideBlockAnimation get elastic =>
      const ElasticSlideBlockAnimation();

  /// Depth/parallax scale animation.
  static DepthParallaxBlockAnimation get depth =>
      const DepthParallaxBlockAnimation();

  /// Cinematic animation with blur, scale, and perspective.
  static CinematicBlockAnimation cinematic({
    double? baseDistance,
    double? distanceMultiplier,
    double? rotation,
    double? blurSigma,
    double? perspective,
  }) {
    return CinematicBlockAnimation(
      baseDistance: baseDistance,
      distanceMultiplier: distanceMultiplier,
      rotation: rotation,
      blurSigma: blurSigma,
      perspective: perspective,
    );
  }

  /// Grow from the corner that matches the block position.
  static ExpandCornerBlockAnimation expandFromCorner({
    double? startScale,
    double? overshoot,
  }) {
    return ExpandCornerBlockAnimation(
      startScale: startScale,
      overshoot: overshoot,
    );
  }
}
