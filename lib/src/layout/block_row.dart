import 'package:block_dialog/src/layout/blocks/block.dart';

/// A horizontal row of blocks inside a dialog.
class BlockRow {
  /// Create a row of blocks.
  BlockRow({
    required List<Block> blocks,
    this.freeze,
    this.ignoreInPositionResolving = false,
    this.matchBlocksHeight = false,
    this.width,
  }) : blocks = List<Block>.unmodifiable(blocks);

  /// Controls whether this row stays outside the scrollable area.
  ///
  /// - `true`: always frozen.
  /// - `false`: never frozen.
  /// - `null`: use default behavior:
  ///   - first row is frozen when it contains a single [BlockText]
  ///     with `isDialogTitle = true`
  ///   - last row is frozen when it contains only [BlockButton] blocks
  ///
  /// Frozen rows can be placed only at the beginning and/or the end of
  /// the dialog rows list. Otherwise freezing is turned off for the whole
  /// dialog (and an assertion fails in debug mode).
  final bool? freeze;

  /// If true, skip auto position resolving for these blocks. They get
  /// [BlockPosition.middle] unless they have a [BlockOverride.position].
  final bool ignoreInPositionResolving;

  /// Blocks displayed in this row.
  final List<Block> blocks;

  /// Width of this row, instead of the dialog width.
  final double? width;

  /// If true, the blocks in this row will have the same height: the height
  /// of the tallest block.
  ///
  /// Only set this when you can't give the blocks a fixed height, because it
  /// uses [IntrinsicHeight], which is relatively expensive.
  final bool matchBlocksHeight;

  /// Copy this row, replacing the given values.
  BlockRow copyWith({
    List<Block>? blocks,
    bool? freeze,
    bool? ignoreInPositionResolving,
    bool? matchBlocksHeight,
    double? width,
  }) {
    return BlockRow(
      blocks: blocks ?? this.blocks,
      freeze: freeze ?? this.freeze,
      ignoreInPositionResolving:
          ignoreInPositionResolving ?? this.ignoreInPositionResolving,
      matchBlocksHeight: matchBlocksHeight ?? this.matchBlocksHeight,
      width: width ?? this.width,
    );
  }
}
