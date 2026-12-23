import 'package:block_dialog/src/layout/block_row.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/layout/blocks/block_button.dart';
import 'package:block_dialog/src/layout/blocks/block_checkbox.dart';
import 'package:block_dialog/src/layout/blocks/block_custom.dart';
import 'package:block_dialog/src/layout/blocks/block_text.dart';
import 'package:block_dialog/src/layout/blocks/block_text_field.dart';
import 'package:block_dialog/src/layout/blocks/single_select_block.dart';
import 'package:block_dialog/src/models/blocks_result.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/utils/position_resolver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Called with an error to show in the dialog's error banner.
typedef BlockErrorCallback = void Function(Object error);

/// Called with the dialog result once the exit animation has finished.
typedef BlockResultCallback = void Function(BlocksResult<Object?> result);

/// Coordinates the blocks of one dialog: positions, values, validation,
/// errors and animations.
///
/// Every block callback receives the controller, so blocks can read and
/// change each other by `blockTag`:
///
/// ```dart
/// onChanged: (value, controller) {
///   controller.block<BlockButton>('submit')?.setEnabled(value);
/// }
/// ```
class BlockDialogController {
  /// Create a controller.
  ///
  /// [onError] is called (in addition to the error banner) every time an
  /// error is shown. [onAnimateOutComplete] is called with the result when
  /// the exit animation has finished.
  BlockDialogController({this.onError, this.onAnimateOutComplete});

  /// Called after the dialog finishes its animate-out.
  final BlockResultCallback? onAnimateOutComplete;

  /// Called whenever an error is shown in the error banner.
  final BlockErrorCallback? onError;

  AnimationController? _animation;
  TextDirection? _textDirection;
  DialogConfig _config = const DialogConfig();
  List<BlockRow> _rows = const [];
  final List<Block> _blocks = [];
  final List<Block> _retiredBlocks = [];
  final List<Block> _discardedBlocks = [];
  final Map<String, Block> _blocksByTag = {};
  final ValueNotifier<String?> _error = ValueNotifier<String?>(null);
  final ValueNotifier<int> _layoutTick = ValueNotifier<int>(0);
  bool _initialized = false;
  bool _disposed = false;
  bool _isAnimating = false;
  bool _isReplacingRows = false;

  /// Whether [initialize] has been called.
  bool get isInitialized => _initialized;

  /// Whether an enter/exit/step animation is running.
  bool get isAnimating => _isAnimating;

  /// Whether [replaceRows] is swapping the rows.
  bool get isReplacingRows => _isReplacingRows;

  /// The rows currently shown.
  List<BlockRow> get rows => _rows;

  /// Notifies when the rows or the visibility of a block change.
  Listenable get layoutListenable => _layoutTick;

  /// The message shown in the error banner, or null.
  String? get errorMessage => _error.value;

  /// Notifies when [errorMessage] changes.
  ValueListenable<String?> get errorListenable => _error;

  /// The animation that drives the blocks, once initialized.
  AnimationController? get animation => _animation;

  /// Attach the [rows] and the [animationController] to this controller.
  ///
  /// The dialog calls this for you. Call it yourself only when you build
  /// the content with your own [AnimationController]. The controller takes
  /// ownership of [animationController] and disposes it in [dispose].
  void initialize({
    required AnimationController animationController,
    required List<BlockRow> rows,
    required TextDirection? textDirection,
    DialogConfig config = const DialogConfig(),
  }) {
    assert(!_initialized, 'BlockDialogController is already initialized.');
    assert(!_disposed, 'BlockDialogController was disposed.');
    _animation = animationController;
    _textDirection = textDirection ?? config.textDirection;
    _config = config;
    _setRows(rows);
    _initialized = true;
  }

  void _setRows(List<BlockRow> rows) {
    final blocks = rows.expand((row) => row.blocks).toList(growable: false);
    for (final block in blocks) {
      if (block.isDisposed) {
        throw FlutterError.fromParts([
          ErrorSummary('A disposed block was given to a dialog.'),
          ErrorDescription(
            'Blocks are disposed when their dialog closes and cannot be '
            'reused. The block was: $block (blockTag: ${block.blockTag}).',
          ),
          ErrorHint('Create new BlockRow and Block objects for every dialog.'),
        ]);
      }
    }
    assert(() {
      final seen = <String>{};
      for (final block in blocks) {
        final tag = block.blockTag;
        if (tag == null) continue;
        if (!seen.add(tag)) {
          throw AssertionError(
            'Duplicate Block tags detected: "$tag". '
            'Each block must have a unique tag.',
          );
        }
      }
      return true;
    }());

    for (final block in _blocks) {
      block.visibilityListenable.removeListener(_onVisibilityChanged);
    }
    _blocks
      ..clear()
      ..addAll(blocks);
    for (final block in _blocks) {
      block.visibilityListenable.addListener(_onVisibilityChanged);
    }

    _blocksByTag.clear();
    // Earlier steps first, so the current blocks win a shared tag.
    // In release builds the first block wins a duplicate tag inside a step.
    for (final block in [..._retiredBlocks, ..._blocks.reversed]) {
      final tag = block.blockTag;
      if (tag != null && tag.isNotEmpty) _blocksByTag[tag] = block;
    }
    _rows = List<BlockRow>.unmodifiable(rows);
    _resolveLayout();
  }

  void _onVisibilityChanged() {
    if (_disposed) return;
    _resolveLayout();
  }

  /// Compute positions and stagger from the visible blocks.
  void _resolveLayout() {
    final resolvable = _rows
        .where((row) => !row.ignoreInPositionResolving)
        .map((row) => row.blocks.where((block) => block.visible).toList())
        .where((blocks) => blocks.isNotEmpty)
        .toList(growable: false);
    for (var rowIndex = 0; rowIndex < resolvable.length; rowIndex++) {
      final row = resolvable[rowIndex];
      for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
        final block = row[columnIndex];
        block.staggerStart = (rowIndex * _config.staggerStep).clamp(
          0.0,
          _config.maxStagger,
        );
        block.resolvePosition(
          PositionResolver.resolve(
            PositionResolvingData(
              rowIndex: rowIndex,
              rowCount: resolvable.length,
              columnIndex: columnIndex,
              columnCount: row.length,
            ),
            _textDirection,
          ),
        );
      }
    }
    for (final block
        in _rows
            .where((row) => row.ignoreInPositionResolving)
            .expand((row) => row.blocks)) {
      block.resolvePosition(BlockPosition.middle);
    }
    _layoutTick.value = _layoutTick.value + 1;
  }

  /// Collect the values of all visible, tagged blocks.
  ///
  /// Values of earlier steps (see [replaceRows]) are included.
  BlocksResult<Object?> collectResults({
    Object? payload,
    DismissReason dismissReason = DismissReason.button,
  }) {
    final values = <String, dynamic>{};
    for (final block in [..._retiredBlocks, ..._blocks]) {
      final tag = block.blockTag;
      if (tag == null || tag.isEmpty || !block.visible) continue;
      final value = block.readValue();
      if (value == null) continue;
      values[tag] = value;
    }
    return BlocksResult<Object?>(
      dismissReason: dismissReason,
      values: values,
      payload: payload,
    );
  }

  /// The block tagged [tag], or null.
  Block? getBlockByTag(String tag) => _blocksByTag[tag];

  /// The block tagged [tag] if it is a [T], otherwise null.
  T? getBlockByTagAs<T extends Block>(String tag) {
    final block = _blocksByTag[tag];
    return block is T ? block : null;
  }

  /// The block tagged [tag] if it is a [T], otherwise null.
  ///
  /// The short way to reach any block method:
  /// `controller.block<BlockSlider>('volume')?.setValue(0.5)`.
  /// In debug mode a missing tag or a wrong type is reported in the console.
  T? block<T extends Block>(String tag) => _find<T>(tag);

  T? _find<T extends Block>(String tag) {
    final block = _blocksByTag[tag];
    if (block is T) return block;
    assert(() {
      debugPrint(
        block == null
            ? 'block_dialog: no block with blockTag "$tag".'
            : 'block_dialog: block "$tag" is a ${block.runtimeType}, '
                  'not a $T.',
      );
      return true;
    }());
    return null;
  }

  /// Check every visible block with [Block.validate].
  ///
  /// Invalid blocks are shaken when [shake] is true, and the first error is
  /// shown in the error banner when [showError] is true.
  /// Returns true when every block is valid.
  bool validate({bool shake = true, bool showError = true}) {
    String? firstError;
    for (final block in _blocks) {
      if (!block.visible) continue;
      final error = block.validate();
      if (error == null) continue;
      firstError ??= error;
      if (shake) block.shake();
    }
    if (firstError == null) {
      hideError();
      return true;
    }
    if (showError) this.showError(firstError);
    return false;
  }

  /// Show [error] in the dialog's error banner.
  void showError(Object error) {
    if (_disposed) return;
    _error.value = error.toString();
    onError?.call(error);
  }

  /// Hide the error banner.
  void hideError() {
    if (_disposed) return;
    _error.value = null;
  }

  /// Show or hide the block tagged [blockTag]. Returns true on success.
  bool setBlockVisible(String blockTag, bool visible) {
    final block = _find<Block>(blockTag);
    if (block == null) return false;
    block.setVisible(visible);
    return true;
  }

  /// Update the text of a tagged [BlockText]. Returns true on success.
  bool setBlockText(String blockTag, String text) {
    final block = _find<BlockText>(blockTag);
    if (block == null) return false;
    block.setText(text);
    return true;
  }

  /// Update the label of a tagged [BlockButton]. Returns true on success.
  bool setBlockButtonLabel(String blockTag, String? label) {
    final block = _find<BlockButton>(blockTag);
    if (block == null) return false;
    block.setLabel(label);
    return true;
  }

  /// Run the tap action of a tagged [BlockButton], as if the user tapped it.
  ///
  /// Does nothing while the button is disabled or loading.
  Future<void> performButtonTap(String blockTag) async {
    final block = _find<BlockButton>(blockTag);
    if (block == null) return;
    await block.handleTap(this);
  }

  /// Enable or disable a tagged [BlockButton]. Returns true on success.
  bool setBlockButtonEnabled(String blockTag, bool enabled) {
    final block = _find<BlockButton>(blockTag);
    if (block == null) return false;
    block.setEnabled(enabled);
    return true;
  }

  /// Update the checked value of a tagged [BlockCheckbox].
  /// Returns true on success.
  bool setBlockCheckboxValue(String blockTag, bool? value) {
    final block = _find<BlockCheckbox>(blockTag);
    if (block == null) return false;
    block.setValue(value);
    return true;
  }

  /// Toggle the checked value of a tagged [BlockCheckbox].
  /// Returns true on success.
  bool toggleBlockCheckboxValue(String blockTag) {
    final block = _find<BlockCheckbox>(blockTag);
    if (block == null) return false;
    block.toggleValue();
    return true;
  }

  /// Enable or disable a tagged [BlockCheckbox]. Returns true on success.
  bool setBlockCheckboxEnabled(String blockTag, bool enabled) {
    final block = _find<BlockCheckbox>(blockTag);
    if (block == null) return false;
    block.setEnabled(enabled);
    return true;
  }

  /// Update the selected value of a tagged [BlockRadioGroup].
  ///
  /// Pass null to clear the selection. Returns false when the tag is not
  /// found, or the value is not an enabled option.
  bool setBlockRadioGroupValue<T>(String blockTag, T? value) {
    final block = _find<SingleSelectBlock<dynamic>>(blockTag);
    if (block == null) return false;
    return block.trySetSelectedValue(value);
  }

  /// Enable or disable one option of a tagged [BlockRadioGroup].
  /// Returns true on success.
  bool setBlockRadioGroupOptionEnabled<T>(
    String blockTag,
    T option,
    bool enabled,
  ) {
    final block = _find<SingleSelectBlock<dynamic>>(blockTag);
    if (block == null) return false;
    return block.trySetOptionEnabled(option, enabled);
  }

  /// Update the title of a tagged [BlockRadioGroup]. Returns true on success.
  bool setBlockRadioGroupTitle(String blockTag, String? title) {
    final block = _find<SingleSelectBlock<dynamic>>(blockTag);
    if (block == null) return false;
    block.setTitle(title);
    return true;
  }

  /// Update the text of a tagged [BlockTextField]. Returns true on success.
  bool setBlockTextFieldText(String blockTag, String text) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.setText(text);
    return true;
  }

  /// Append [text] to a tagged [BlockTextField]. Returns true on success.
  bool appendBlockTextFieldText(String blockTag, String text) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.appendText(text);
    return true;
  }

  /// Update the error text of a tagged [BlockTextField].
  /// Pass null to clear it. Returns true on success.
  bool setBlockTextFieldErrorText(String blockTag, String? errorText) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.setErrorText(errorText);
    return true;
  }

  /// Enable or disable a tagged [BlockTextField]. Returns true on success.
  bool setBlockTextFieldEnabled(String blockTag, bool enabled) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.setEnabled(enabled);
    return true;
  }

  /// Set read-only on a tagged [BlockTextField]. Returns true on success.
  bool setBlockTextFieldReadOnly(String blockTag, bool readOnly) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.setReadOnly(readOnly);
    return true;
  }

  /// Clear the text of a tagged [BlockTextField]. Returns true on success.
  bool clearBlockTextField(String blockTag) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.clear();
    return true;
  }

  /// Request focus on a tagged [BlockTextField]. Returns true on success.
  bool focusBlockTextField(String blockTag) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.focus();
    return true;
  }

  /// Unfocus a tagged [BlockTextField]. Returns true on success.
  bool unfocusBlockTextField(String blockTag) {
    final block = _find<BlockTextField>(blockTag);
    if (block == null) return false;
    block.unfocus();
    return true;
  }

  /// Update the selected value of a tagged [BlockDropdown].
  ///
  /// Pass null to clear the selection. Returns false when the tag is not
  /// found, or the value is not an enabled option.
  bool setBlockDropdownValue<T>(String blockTag, T? value) =>
      setBlockRadioGroupValue<T>(blockTag, value);

  /// Enable or disable one option of a tagged [BlockDropdown].
  /// Returns true on success.
  bool setBlockDropdownOptionEnabled<T>(
    String blockTag,
    T option,
    bool enabled,
  ) => setBlockRadioGroupOptionEnabled<T>(blockTag, option, enabled);

  /// Update the title of a tagged [BlockDropdown]. Returns true on success.
  bool setBlockDropdownTitle(String blockTag, String? title) =>
      setBlockRadioGroupTitle(blockTag, title);

  /// The controller of a tagged [BlockCustom], if it is a [T].
  T? getBlockCustomController<T extends BlockCustomController>(
    String blockTag,
  ) {
    final controller = _find<BlockCustom>(blockTag)?.blockController;
    return controller is T ? controller : null;
  }

  /// Rebuild the block tagged [blockTag].
  void rebuildBlock(String blockTag) {
    _find<Block>(blockTag)?.rebuild();
  }

  /// Shake the block tagged [blockTag].
  void shakeBlock(String blockTag) {
    _find<Block>(blockTag)?.shake();
  }

  /// Play the animate-in sequence.
  void animateIn() {
    _animation?.forward();
  }

  /// Play the animate-out sequence, then call [onAnimateOutComplete] with
  /// [results]. Does nothing while another animation is running.
  Future<void> animateOut(BlocksResult<Object?> results) async {
    if (_isAnimating || _disposed) return;
    _isAnimating = true;
    try {
      await _animation?.reverse().orCancel;
    } on TickerCanceled {
      return;
    } finally {
      _isAnimating = false;
    }
    onAnimateOutComplete?.call(results);
  }

  /// Close the dialog from code with [DismissReason.programmatic].
  ///
  /// The current values are returned with [payload].
  Future<void> close([Object? payload]) {
    return animateOut(
      collectResults(
        payload: payload,
        dismissReason: DismissReason.programmatic,
      ),
    );
  }

  /// Replace the rows of the open dialog, for multi-step flows.
  ///
  /// The current blocks animate out and the new [rows] animate in. With
  /// [keepValues] (the default) the values of the previous blocks stay in
  /// the final result; a new block with the same tag replaces the old value.
  Future<void> replaceRows(
    List<BlockRow> rows, {
    bool keepValues = true,
  }) async {
    if (_isAnimating || _disposed) return;
    _isAnimating = true;
    _isReplacingRows = true;
    try {
      try {
        await _animation?.reverse().orCancel;
      } on TickerCanceled {
        return;
      }
      if (_disposed) return;
      for (final block in _blocks) {
        block.visibilityListenable.removeListener(_onVisibilityChanged);
      }
      (keepValues ? _retiredBlocks : _discardedBlocks).addAll(_blocks);
      _blocks.clear();
      hideError();
      _setRows(rows);
      try {
        await _animation?.forward().orCancel;
      } on TickerCanceled {
        return;
      }
    } finally {
      _isReplacingRows = false;
      _isAnimating = false;
    }
  }

  /// Dispose the blocks, the animation controller and the notifiers.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final block in _blocks) {
      block.visibilityListenable.removeListener(_onVisibilityChanged);
    }
    for (final block in [..._blocks, ..._retiredBlocks, ..._discardedBlocks]) {
      block.dispose();
    }
    _animation?.dispose();
    _error.dispose();
    _layoutTick.dispose();
  }
}
