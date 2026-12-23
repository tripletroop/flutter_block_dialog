import 'package:block_dialog/src/core/block_dialog_content.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/core/block_dialog_host.dart';
import 'package:block_dialog/src/layout/block_row.dart';
import 'package:block_dialog/src/layout/blocks/block_button.dart';
import 'package:block_dialog/src/layout/blocks/block_text.dart';
import 'package:block_dialog/src/layout/blocks/block_text_field.dart';
import 'package:block_dialog/src/models/blocks_result.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Public API for showing block-based dialogs.
abstract final class BlockDialog {
  /// Show a block-based dialog and return its [BlocksResult].
  ///
  /// [T] is the type of the payload returned by the [BlockButton] that
  /// closed the dialog (see [BlockButton.payload]).
  ///
  /// - [rows] define the layout (each row contains blocks). Create new rows
  ///   for every call: blocks are disposed when the dialog closes.
  /// - [barrierDismissible] controls tap-outside dismissal.
  /// - [config] customizes styling, spacing, and animations. Defaults to
  ///   the [BlockDialogTheme] of the app, if any.
  /// - [errorBuilder] allows custom error UI when a block reports an error.
  ///   Call its `hideError` callback to clear the error.
  /// - [useRootNavigator], [routeSettings] and [anchorPoint] are passed to
  ///   [showDialog]. [barrierLabel] is announced by screen readers.
  ///
  /// Returns null when the route is removed without a result.
  static Future<BlocksResult<T>?> show<T>(
    BuildContext context, {
    required List<BlockRow> rows,
    bool barrierDismissible = true,
    DialogConfig? config,
    @Deprecated('Use config instead. Will be removed in 8.0.0.')
    DialogConfig? configs,
    BlockErrorBuilder? errorBuilder,
    bool useRootNavigator = true,
    RouteSettings? routeSettings,
    String? barrierLabel,
    Offset? anchorPoint,
  }) {
    return _show<T>(
      context,
      rows: rows,
      barrierDismissible: barrierDismissible,
      config: config ?? configs,
      errorBuilder: errorBuilder,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      barrierLabel: barrierLabel,
      anchorPoint: anchorPoint,
      presentation: BlockDialogPresentation.dialog,
    );
  }

  /// Like [show], but places the dialog at the bottom of the screen, like a
  /// bottom sheet. It can be dragged down to dismiss when
  /// [barrierDismissible] is true.
  static Future<BlocksResult<T>?> showSheet<T>(
    BuildContext context, {
    required List<BlockRow> rows,
    bool barrierDismissible = true,
    DialogConfig? config,
    BlockErrorBuilder? errorBuilder,
    bool useRootNavigator = true,
    RouteSettings? routeSettings,
    String? barrierLabel,
  }) {
    return _show<T>(
      context,
      rows: rows,
      barrierDismissible: barrierDismissible,
      config: config,
      errorBuilder: errorBuilder,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      barrierLabel: barrierLabel,
      presentation: BlockDialogPresentation.sheet,
    );
  }

  static Future<BlocksResult<T>?> _show<T>(
    BuildContext context, {
    required List<BlockRow> rows,
    required bool barrierDismissible,
    required DialogConfig? config,
    required BlockErrorBuilder? errorBuilder,
    required bool useRootNavigator,
    required RouteSettings? routeSettings,
    required String? barrierLabel,
    Offset? anchorPoint,
    required BlockDialogPresentation presentation,
  }) {
    final effectiveConfig = DialogConfig.resolve(context, config);
    return showDialog<BlocksResult<T>>(
      context: context,
      barrierColor: Colors.transparent,
      // The host draws its own animated, dismissible barrier.
      barrierDismissible: false,
      useSafeArea: false,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      anchorPoint: anchorPoint,
      builder: (_) => BlockDialogHost<T>(
        rows: rows,
        configs: effectiveConfig,
        barrierDismissible: barrierDismissible,
        barrierLabel: barrierLabel,
        errorBuilder: errorBuilder,
        presentation: presentation,
      ),
    );
  }

  /// Build dialog content without showing a route.
  ///
  /// Useful for embedding inside custom containers or bottom sheets. If
  /// [controller] is not initialized yet, the content initializes it and
  /// plays the entrance animation. Dispose the controller when done.
  static Widget buildContent({
    Key? key,
    required List<BlockRow> rows,
    required BlockDialogController controller,
    DialogConfig config = const DialogConfig(),
    @Deprecated('Use config instead. Will be removed in 8.0.0.')
    DialogConfig? configs,
    BlockErrorBuilder? errorBuilder,
  }) {
    return BlockDialogContent(
      key: key,
      rows: rows,
      controller: controller,
      configs: configs ?? config,
      errorBuilder: errorBuilder,
    );
  }

  /// Show a message with a single button. Completes when it is closed.
  static Future<void> alert(
    BuildContext context, {
    String? title,
    required String message,
    String? buttonLabel,
    bool barrierDismissible = true,
    DialogConfig? config,
  }) async {
    final labels = _labels(context);
    await show<void>(
      context,
      barrierDismissible: barrierDismissible,
      config: config,
      rows: [
        if (title != null) _titleRow(title),
        BlockRow(blocks: [BlockText(message)]),
        BlockRow(
          blocks: [
            BlockButton(label: buttonLabel ?? labels.ok, isPositive: true),
          ],
        ),
      ],
    );
  }

  /// Ask the user to confirm. Returns true only when the confirm button was
  /// pressed.
  ///
  /// Set [isDestructive] for actions like "Delete".
  static Future<bool> confirm(
    BuildContext context, {
    String? title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
    bool barrierDismissible = true,
    DialogConfig? config,
  }) async {
    final labels = _labels(context);
    final result = await show<bool>(
      context,
      barrierDismissible: barrierDismissible,
      config: config,
      rows: [
        if (title != null) _titleRow(title),
        BlockRow(blocks: [BlockText(message)]),
        BlockRow(
          blocks: [
            BlockButton(label: cancelLabel ?? labels.cancel, payload: false),
            BlockButton(
              label: confirmLabel ?? labels.ok,
              payload: true,
              isPositive: true,
              isDestructive: isDestructive,
            ),
          ],
        ),
      ],
    );
    return result?.payload == true;
  }

  /// Ask the user for a line of text. Returns the text, or null when the
  /// dialog was canceled.
  ///
  /// [validator] runs when the confirm button is pressed; return an error
  /// message to keep the dialog open.
  static Future<String?> prompt(
    BuildContext context, {
    String? title,
    String? message,
    String? hintText,
    String? initialText,
    String? confirmLabel,
    String? cancelLabel,
    String? Function(String value)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    bool barrierDismissible = true,
    DialogConfig? config,
  }) async {
    const fieldTag = 'block_dialog.prompt.text';
    const confirmTag = 'block_dialog.prompt.confirm';
    final labels = _labels(context);
    final result = await show<bool>(
      context,
      barrierDismissible: barrierDismissible,
      config: config,
      rows: [
        if (title != null) _titleRow(title),
        if (message != null) BlockRow(blocks: [BlockText(message)]),
        BlockRow(
          blocks: [
            BlockTextField(
              blockTag: fieldTag,
              hintText: hintText,
              initialText: initialText,
              validator: validator,
              keyboardType: keyboardType,
              obscureText: obscureText,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_, controller) =>
                  controller.performButtonTap(confirmTag),
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockButton(label: cancelLabel ?? labels.cancel, payload: false),
            BlockButton(
              blockTag: confirmTag,
              label: confirmLabel ?? labels.ok,
              payload: true,
              isPositive: true,
              validateBlocks: true,
            ),
          ],
        ),
      ],
    );
    if (result?.payload != true) return null;
    return result!.tryGetValue<String>(fieldTag);
  }

  static BlockRow _titleRow(String title) =>
      BlockRow(blocks: [BlockText(title, isDialogTitle: true)]);

  static ({String ok, String cancel}) _labels(BuildContext context) {
    final localizations = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    return (
      ok: localizations?.okButtonLabel ?? 'OK',
      cancel: localizations?.cancelButtonLabel ?? 'Cancel',
    );
  }
}
