import 'package:block_dialog/src/animations/block_animation_wrapper.dart';
import 'package:block_dialog/src/animations/block_shake_wrapper.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/models/block_override.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/utils/decoration_builder.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Resolved position of a block inside the dialog grid.
///
/// It decides which corners are rounded and which direction the block
/// animates from.
enum BlockPosition {
  /// Top row, spanning the whole width.
  top,

  /// Top row, first block from the left.
  topLeft,

  /// Top row, last block on the right.
  topRight,

  /// A block with no outer edge.
  middle,

  /// A middle row, first block from the left.
  middleLeft,

  /// A middle row, last block on the right.
  middleRight,

  /// Bottom row, spanning the whole width.
  bottom,

  /// Bottom row, first block from the left.
  bottomLeft,

  /// Bottom row, last block on the right.
  bottomRight,

  /// The only block of the dialog.
  full,
}

/// Base class of every block.
///
/// A block is a stateful object: it keeps its current value (text, selection,
/// enabled state…) between rebuilds. Create new blocks for every dialog you
/// show; a block is disposed when its dialog closes and cannot be reused.
///
/// To write your own block, extend this class and implement [buildContent].
/// Override [readValue] to contribute to [BlocksResult.values], and
/// [validate] to take part in [BlockDialogController.validate].
abstract class Block {
  /// Create a block.
  Block({
    required this.flex,
    this.override,
    this.blockTag,
    this.minHeight,
    bool visible = true,
  }) : _visible = ValueNotifier<bool>(visible);

  /// Flex factor when the block is laid out inside a [BlockRow].
  final int flex;

  /// Optional overrides for position/animation on a per-block basis.
  final BlockOverride? override;

  /// Minimum height for this block.
  final double? minHeight;

  /// Unique tag used to reach this block from the [BlockDialogController]
  /// and as its key in [BlocksResult.values].
  final String? blockTag;

  BlockPosition? _resolvedPosition;
  final ValueNotifier<int> _shakeTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _rebuildTick = ValueNotifier<int>(0);
  final ValueNotifier<bool> _visible;
  bool _disposed = false;

  /// Point (0..1) of the dialog animation at which this block starts moving.
  /// Set by the dialog.
  @internal
  double staggerStart = 0;

  /// Shake this block horizontally to attract attention.
  void shake() {
    _shakeTick.value = _shakeTick.value + 1;
  }

  /// Rebuild this block's widget.
  void rebuild() {
    _rebuildTick.value = _rebuildTick.value + 1;
  }

  /// Whether this block is shown.
  ///
  /// Hidden blocks take no space, are skipped by
  /// [BlockDialogController.validate] and are left out of the results.
  bool get visible => _visible.value;

  /// Show or hide this block.
  void setVisible(bool visible) {
    _visible.value = visible;
  }

  /// Notifies when [visible] changes. Used by the dialog layout.
  @internal
  ValueListenable<bool> get visibilityListenable => _visible;

  /// Build the widget content for this block.
  @protected
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  );

  /// Set the position computed by the dialog layout.
  ///
  /// [BlockOverride.position], when given, always wins.
  @internal
  void resolvePosition(BlockPosition position) {
    _resolvedPosition = position;
  }

  /// Read the value this block contributes to [BlocksResult.values].
  ///
  /// Return null to contribute nothing.
  dynamic readValue() => null;

  /// Check this block's value.
  ///
  /// Return an error message, or null when the value is valid. Blocks that
  /// can show an error (like [BlockTextField]) should display it too.
  String? validate() => null;

  /// The radius used for clipping and the block decoration, from the
  /// block position and [DialogConfig.borderRadius].
  BorderRadius borderRadiusFor(DialogConfig configs) =>
      DecorationBuilder.buildBorderRadius(
        position: blockPosition,
        radius: configs.borderRadius,
      );

  /// The resolved position: [BlockOverride.position] or the position
  /// computed from the grid.
  BlockPosition? get blockPosition => override?.position ?? _resolvedPosition;

  /// Whether this block draws the dialog's background and stroke.
  @protected
  bool get usesDialogDecoration => true;

  /// Whether this block gets [DialogConfig.childrenPadding] (or
  /// [BlockOverride.padding]) around its content.
  @protected
  bool get usesContentPadding => true;

  /// Whether [dispose] has been called.
  bool get isDisposed => _disposed;

  /// Release the resources of this block. Called when its dialog closes.
  @mustCallSuper
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _shakeTick.dispose();
    _rebuildTick.dispose();
    _visible.dispose();
  }

  /// Build the full block widget with decoration and animation.
  Widget build(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
    double blockMinHeight,
  ) {
    return ValueListenableBuilder<int>(
      valueListenable: _rebuildTick,
      builder: (_, _, _) => BlockShakeWrapper(
        shakeTick: _shakeTick,
        child: AnimatedBlockWrapper(
          position: override?.animationPosition ?? blockPosition,
          animationController: controller.animation,
          blockAnimation: override?.customAnimation ?? configs.blockAnimation,
          staggerStart: staggerStart,
          child: Container(
            width: double.infinity,
            padding: usesContentPadding
                ? override?.padding ?? configs.childrenPadding
                : EdgeInsets.zero,
            constraints: BoxConstraints(minHeight: blockMinHeight),
            decoration: usesDialogDecoration
                ? DecorationBuilder.build(
                    borderRadius: borderRadiusFor(configs),
                    configs: configs,
                  )
                : null,
            child: Builder(
              builder: (context) {
                final direction = configs.textDirection;
                if (direction != null) {
                  return Directionality(
                    textDirection: direction,
                    child: buildContent(context, controller, configs),
                  );
                }
                return buildContent(context, controller, configs);
              },
            ),
          ),
        ),
      ),
    );
  }
}
