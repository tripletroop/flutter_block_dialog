import 'dart:math';

import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/block_row.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/layout/blocks/block_button.dart';
import 'package:block_dialog/src/layout/blocks/block_text.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/utils/intersperse_extension.dart';
import 'package:block_dialog/src/widgets/dialog_error.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a custom error banner. Call [hideError] to dismiss it.
typedef BlockErrorBuilder = Widget Function(
  String errorMessage,
  VoidCallback hideError,
  double? width,
);

/// Lays out the rows of blocks and the error banner.
///
/// Used by [BlockDialog.show], and returned by [BlockDialog.buildContent]
/// to embed a dialog's content anywhere. When [controller] is not
/// initialized yet, this widget initializes it and plays the entrance
/// animation itself; dispose the controller when you no longer need it.
class BlockDialogContent extends StatefulWidget {
  /// Create the content of a dialog.
  const BlockDialogContent({
    super.key,
    required this.rows,
    required this.controller,
    this.configs = const DialogConfig(),
    this.errorBuilder,
  });

  /// Rows displayed in order, used to initialize [controller].
  final List<BlockRow> rows;

  /// Controller used for block interactions/animations.
  final BlockDialogController controller;

  /// Visual styling and animation configuration for the dialog and all the
  /// children blocks.
  final DialogConfig configs;

  /// Optional custom error banner.
  final BlockErrorBuilder? errorBuilder;

  @override
  State<BlockDialogContent> createState() => _BlockDialogContentState();
}

class _BlockDialogContentState extends State<BlockDialogContent>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    if (!controller.isInitialized) {
      controller.initialize(
        animationController: AnimationController(
          vsync: this,
          duration: widget.configs.animationDuration,
          reverseDuration: widget.configs.animationDuration * 0.7,
        ),
        rows: widget.rows,
        textDirection: widget.configs.textDirection,
        config: widget.configs,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.animateIn();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final configs = widget.configs;
    final mediaSize = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = (mediaSize.height - bottomInset).clamp(
      0.0,
      double.infinity,
    );
    final effectiveMaxHeight = (configs.maxHeight ?? availableHeight * 0.8)
        .clamp(0.0, availableHeight);
    final width = configs.resolveWidth(mediaSize.width);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: effectiveMaxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListenableBuilder(
              listenable: controller.layoutListenable,
              builder: (context, _) => AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _buildDialogRows(context, width),
              ),
            ),
          ),
          ValueListenableBuilder<String?>(
            valueListenable: controller.errorListenable,
            builder: (context, message, _) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: message == null
                  ? const SizedBox.shrink()
                  : (widget.errorBuilder?.call(
                          message,
                          controller.hideError,
                          width,
                        ) ??
                        DialogError(
                          errorMessage: message,
                          onClear: controller.hideError,
                          width: width,
                          configs: configs,
                        )),
            ),
          ),
        ],
      ),
    );
  }

  /// The rows to lay out, with hidden blocks (and empty rows) removed.
  List<BlockRow> _visibleRows() {
    final rows = widget.controller.isInitialized
        ? widget.controller.rows
        : widget.rows;
    return [
      for (final row in rows)
        if (row.blocks.any((block) => block.visible))
          row.blocks.every((block) => block.visible)
              ? row
              : row.copyWith(
                  blocks: row.blocks.where((block) => block.visible).toList(),
                ),
    ];
  }

  Widget _buildDialogRows(BuildContext context, double width) {
    final rows = _visibleRows();
    var frozenStates = _resolveFrozenStates(rows);
    if (!_hasValidFrozenRowsPlacement(frozenStates)) {
      assert(
        false,
        'Frozen rows can only appear at the start and/or end of the rows '
        'list. Freezing is turned off for this dialog.',
      );
      frozenStates = List<bool>.filled(rows.length, false);
    }

    if (frozenStates.every((isFrozen) => !isFrozen)) {
      return SingleChildScrollView(
        child: _buildRowsColumn(context, rows, width),
      );
    }

    final topFrozenCount = frozenStates
        .takeWhile((isFrozen) => isFrozen)
        .length;
    final bottomFrozenCount = frozenStates.reversed
        .takeWhile((isFrozen) => isFrozen)
        .length;
    final middleEnd = max(topFrozenCount, rows.length - bottomFrozenCount);
    final topFrozenRows = rows.sublist(0, topFrozenCount);
    final middleScrollableRows = rows.sublist(topFrozenCount, middleEnd);
    final bottomFrozenRows = rows.sublist(middleEnd);

    final spacing = widget.configs.blocksSpacing;
    final sections = <Widget>[
      if (topFrozenRows.isNotEmpty)
        _buildRowsColumn(context, topFrozenRows, width),
      if (middleScrollableRows.isNotEmpty)
        Flexible(
          child: SingleChildScrollView(
            child: _buildRowsColumn(context, middleScrollableRows, width),
          ),
        ),
      if (bottomFrozenRows.isNotEmpty)
        _buildRowsColumn(context, bottomFrozenRows, width),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: sections.intersperse(SizedBox(height: spacing)),
    );
  }

  Widget _buildRowsColumn(
    BuildContext context,
    List<BlockRow> rowsSection,
    double width,
  ) {
    final configs = widget.configs;
    return Column(
      children: rowsSection
          .map<Widget>((blocksRow) {
            final rowMinHeight = blocksRow.blocks
                .map<double>((block) => _minHeightOf(block, blocksRow))
                .reduce(max);
            final row = _buildRow(context, blocksRow, rowMinHeight);
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: blocksRow.width ?? width,
                minHeight: rowMinHeight,
              ),
              child: blocksRow.matchBlocksHeight
                  ? IntrinsicHeight(child: row)
                  : row,
            );
          })
          .intersperse(SizedBox(height: configs.blocksSpacing)),
    );
  }

  double _minHeightOf(Block block, BlockRow row) {
    final explicit = block.minHeight;
    if (explicit != null) return explicit;
    final configs = widget.configs;
    if (block is BlockText &&
        !block.isDialogTitle &&
        block.expand &&
        row.blocks.length == 1) {
      return configs.defaultMinBlockHeight * 2;
    }
    return configs.defaultMinBlockHeight;
  }

  bool _hasValidFrozenRowsPlacement(List<bool> frozenStates) {
    var seenNonFrozen = false;
    var seenFrozenAfterNonFrozen = false;
    for (final isFrozen in frozenStates) {
      if (isFrozen) {
        if (seenNonFrozen) seenFrozenAfterNonFrozen = true;
        continue;
      }
      seenNonFrozen = true;
      if (seenFrozenAfterNonFrozen) return false;
    }
    return true;
  }

  List<bool> _resolveFrozenStates(List<BlockRow> rows) {
    final lastIndex = rows.length - 1;
    return List<bool>.generate(rows.length, (index) {
      final row = rows[index];
      final freeze = row.freeze;
      if (freeze != null) return freeze;

      if (index == 0 &&
          row.blocks.length == 1 &&
          row.blocks.single is BlockText &&
          (row.blocks.single as BlockText).isDialogTitle) {
        return true;
      }

      if (index == lastIndex &&
          row.blocks.isNotEmpty &&
          row.blocks.every((block) => block is BlockButton)) {
        return true;
      }

      return false;
    });
  }

  Widget _buildRow(
    BuildContext context,
    BlockRow blocksRow,
    double blockMinHeight,
  ) {
    final configs = widget.configs;
    return Row(
      textDirection: configs.textDirection,
      crossAxisAlignment: blocksRow.matchBlocksHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: blocksRow.blocks
          .map<Widget>(
            (block) => Flexible(
              flex: block.flex,
              child: block.build(
                context,
                widget.controller,
                configs,
                blockMinHeight,
              ),
            ),
          )
          .intersperse(SizedBox(width: configs.blocksSpacing)),
    );
  }
}
