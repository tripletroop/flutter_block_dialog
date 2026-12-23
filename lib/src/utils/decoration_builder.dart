import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Builds block decorations and corner radii.
class DecorationBuilder {
  /// Build the default block decoration from [DialogConfig].
  static BoxDecoration build({
    required BorderRadiusGeometry borderRadius,
    DialogConfig configs = const DialogConfig(),
  }) {
    return BoxDecoration(
      color: configs.backgroundColor,
      borderRadius: borderRadius,
      border: Border.all(
        color: configs.strokeColor,
        width: configs.strokeWidth,
      ),
    );
  }

  /// Shrink every corner of [radius] by [by], never below zero.
  static BorderRadius deflate(BorderRadius radius, double by) {
    Radius shrink(Radius r) => Radius.elliptical(
      (r.x - by).clamp(0.0, double.infinity),
      (r.y - by).clamp(0.0, double.infinity),
    );
    return BorderRadius.only(
      topLeft: shrink(radius.topLeft),
      topRight: shrink(radius.topRight),
      bottomLeft: shrink(radius.bottomLeft),
      bottomRight: shrink(radius.bottomRight),
    );
  }

  /// Resolve the border radius for a block based on its position.
  static BorderRadius buildBorderRadius({
    BlockPosition? position,
    double radius = 20,
  }) {
    return BorderRadius.only(
      topLeft:
          [
            BlockPosition.full,
            BlockPosition.top,
            BlockPosition.topLeft,
          ].contains(position)
          ? Radius.circular(radius)
          : Radius.zero,
      topRight:
          [
            BlockPosition.full,
            BlockPosition.top,
            BlockPosition.topRight,
          ].contains(position)
          ? Radius.circular(radius)
          : Radius.zero,
      bottomLeft:
          [
            BlockPosition.full,
            BlockPosition.bottom,
            BlockPosition.bottomLeft,
          ].contains(position)
          ? Radius.circular(radius)
          : Radius.zero,
      bottomRight:
          [
            BlockPosition.full,
            BlockPosition.bottom,
            BlockPosition.bottomRight,
          ].contains(position)
          ? Radius.circular(radius)
          : Radius.zero,
    );
  }
}
