import 'package:block_dialog/src/animations/block_animation/block_animation.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:material_ui/material_ui.dart';

/// Per-block overrides for position, animation and padding.
@immutable
class BlockOverride {
  /// Construct a block override.
  const BlockOverride({
    this.position,
    this.animationPosition,
    this.customAnimation,
    this.padding,
  });

  /// Override the block position used for border radius.
  final BlockPosition? position;

  /// Override the position used for animation direction.
  final BlockPosition? animationPosition;

  /// Use a custom animation for this block.
  final BlockAnimation? customAnimation;

  /// Padding inside this block, instead of [DialogConfig.childrenPadding].
  final EdgeInsetsGeometry? padding;
}
