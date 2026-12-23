import 'dart:async';

import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/models/blocks_result.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/utils/decoration_builder.dart';
import 'package:material_ui/material_ui.dart';

/// A button callback that can block the dialog from closing by returning an
/// error message.
typedef BlockPressedCallback = FutureOr<String?> Function(
  BlocksResult<Object?> result,
  BlockDialogController controller,
);

/// A button callback.
typedef BlockPressedVoidCallback = FutureOr<void> Function(
  BlocksResult<Object?> result,
  BlockDialogController controller,
);

/// Button block that can close the dialog and return a payload.
///
/// When tapped it:
/// 1. runs [BlockDialogController.validate] if [validateBlocks] is true, and
///    stops when a block is invalid;
/// 2. calls [onPressed] or [onPressedWithError], showing a loading
///    indicator while a returned Future runs;
/// 3. shows the error in the error banner (and stays open) when the callback
///    returns an error message or throws;
/// 4. otherwise closes the dialog when [closeOnPress] is true.
class BlockButton extends Block {
  /// Create a button. Either [label] or [child] must be given.
  BlockButton({
    this.child,
    this.loadingWidget,
    String? label,
    super.flex = 1,
    super.override,
    super.minHeight,
    super.blockTag,
    super.visible,
    this.payload,
    this.textStyle,
    this.onPressed,
    this.onPressedWithError,
    bool enabled = true,
    this.closeOnPress = true,
    this.isPositive = false,
    this.isDestructive = false,
    this.validateBlocks = false,
    this.semanticsLabel,
  }) : assert(
         label != null || child != null,
         'Either label or child must be provided',
       ),
       assert(
         onPressed == null || onPressedWithError == null,
         'Cant provide both onPressed and onPressedWithError, only one is allowed',
       ),
       _state = ValueNotifier<_ButtonState>(
         _ButtonState(label: label, enabled: enabled),
       );

  /// Custom content instead of the [label] text.
  final Widget? child;

  /// Widget shown while an async callback runs. Defaults to a small
  /// [CircularProgressIndicator].
  final Widget? loadingWidget;

  /// Extra style for the label.
  final TextStyle? textStyle;

  /// Optional payload passed back with the [BlocksResult].
  final Object? payload;

  /// Whether this is the primary action of the dialog.
  ///
  /// Positive buttons use [DialogConfig.positiveTextStyle] (bold by default)
  /// and are triggered by the Enter key.
  final bool isPositive;

  /// Whether this button performs a destructive action. Its label uses
  /// [DialogConfig.destructiveColor].
  final bool isDestructive;

  /// Whether to close the dialog when pressed.
  final bool closeOnPress;

  /// Whether to run [BlockDialogController.validate] before the callback.
  /// The tap stops (and invalid blocks shake) when any block is invalid.
  final bool validateBlocks;

  /// Label announced by screen readers, when it differs from [label].
  final String? semanticsLabel;

  /// Called when the button is pressed.
  /// Supports both synchronous and asynchronous callbacks.
  /// If a Future is returned, a loading indicator is shown until completion.
  /// If an error message is returned, the dialog stays open and the message
  /// is shown in the error banner.
  final BlockPressedCallback? onPressedWithError;

  /// Called when the button is pressed.
  /// Supports both synchronous and asynchronous callbacks.
  /// If a Future is returned, a loading indicator is shown until completion.
  /// If it throws, the dialog stays open and the error is shown in the
  /// error banner.
  final BlockPressedVoidCallback? onPressed;

  final ValueNotifier<_ButtonState> _state;

  /// The current label.
  String? get label => _state.value.label;

  /// Whether the button can be tapped (ignoring loading).
  bool get enabled => _state.value.enabled;

  /// Whether an async callback is running.
  bool get isLoading => _state.value.loading;

  /// Update the button label. Pass null to remove it.
  void setLabel(String? value) {
    if (_state.value.label == value) return;
    _state.value = _state.value.copyWith(
      label: value,
      clearLabel: value == null,
    );
  }

  /// Enable or disable interaction for this button.
  void setEnabled(bool value) {
    if (_state.value.enabled == value) return;
    _state.value = _state.value.copyWith(enabled: value);
  }

  void _update(_ButtonState Function(_ButtonState state) change) {
    if (isDisposed) return;
    final next = change(_state.value);
    if (next != _state.value) _state.value = next;
  }

  @override
  bool get usesContentPadding => false;

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    final radius = DecorationBuilder.deflate(
      borderRadiusFor(configs),
      configs.strokeWidth,
    );
    return ValueListenableBuilder<_ButtonState>(
      valueListenable: _state,
      builder: (context, state, _) {
        return Semantics(
          button: true,
          enabled: !state.isDisabled,
          label: semanticsLabel,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: state.isDisabled ? null : () => handleTap(controller),
              onHighlightChanged: (value) =>
                  _update((s) => s.copyWith(pressed: value)),
              onHover: (value) => _update((s) => s.copyWith(hovered: value)),
              onFocusChange: (value) =>
                  _update((s) => s.copyWith(focused: value)),
              borderRadius: radius,
              splashFactory: NoSplash.splashFactory,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _backgroundColor(state, configs),
                  borderRadius: radius,
                ),
                child: state.loading
                    ? (loadingWidget ??
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ))
                    : child ??
                          Text(
                            state.label ?? '',
                            style: _labelStyle(state, configs),
                          ),
              ),
            ),
          ),
        );
      },
    );
  }

  TextStyle _labelStyle(_ButtonState state, DialogConfig configs) {
    return (configs.textStyle ?? const TextStyle())
        .merge(
          isPositive
              ? (configs.positiveTextStyle ??
                    const TextStyle(fontWeight: FontWeight.bold))
              : null,
        )
        .merge(
          isDestructive ? TextStyle(color: configs.destructiveColor) : null,
        )
        .merge(textStyle)
        .merge(
          state.isDisabled ? TextStyle(color: configs.disabledColor) : null,
        );
  }

  Color _backgroundColor(_ButtonState state, DialogConfig configs) {
    if (state.pressed) return configs.backgroundColorPressed;
    if ((state.hovered || state.focused) && !state.isDisabled) {
      return Color.lerp(
        configs.backgroundColor,
        configs.backgroundColorPressed,
        0.5,
      )!;
    }
    return configs.backgroundColor;
  }

  /// Run the tap action: validate, call the callback, then close.
  ///
  /// Does nothing while the button is disabled, loading, or while the dialog
  /// is animating.
  Future<void> handleTap(BlockDialogController controller) async {
    if (isDisposed || _state.value.isDisabled || controller.isAnimating) {
      return;
    }
    if (validateBlocks && !controller.validate()) return;

    _update((s) => s.copyWith(loading: true));
    String? error;
    try {
      final result = controller.collectResults(payload: payload);
      final withError = onPressedWithError;
      if (withError != null) {
        error = await withError(result, controller);
      } else {
        await onPressed?.call(result, controller);
      }
    } catch (exception, stack) {
      _update((s) => s.copyWith(loading: false));
      assert(() {
        debugPrint(
          'block_dialog: BlockButton "${label ?? blockTag}" '
          'callback threw: $exception',
        );
        debugPrintStack(stackTrace: stack);
        return true;
      }());
      controller.showError(exception);
      return;
    }
    // The callback may have closed the dialog.
    if (isDisposed) return;
    _update((s) => s.copyWith(loading: false));
    if (error != null) {
      controller.showError(error);
      return;
    }
    if (closeOnPress) {
      // Collect again so changes made by the callback are returned.
      await controller.animateOut(controller.collectResults(payload: payload));
    }
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }
}

@immutable
class _ButtonState {
  const _ButtonState({
    required this.label,
    required this.enabled,
    this.loading = false,
    this.pressed = false,
    this.hovered = false,
    this.focused = false,
  });

  final String? label;
  final bool enabled;
  final bool loading;
  final bool pressed;
  final bool hovered;
  final bool focused;

  _ButtonState copyWith({
    String? label,
    bool clearLabel = false,
    bool? enabled,
    bool? loading,
    bool? pressed,
    bool? hovered,
    bool? focused,
  }) {
    return _ButtonState(
      label: clearLabel ? null : (label ?? this.label),
      enabled: enabled ?? this.enabled,
      loading: loading ?? this.loading,
      pressed: pressed ?? this.pressed,
      hovered: hovered ?? this.hovered,
      focused: focused ?? this.focused,
    );
  }

  bool get isDisabled => !enabled || loading;

  @override
  bool operator ==(Object other) =>
      other is _ButtonState &&
      other.label == label &&
      other.enabled == enabled &&
      other.loading == loading &&
      other.pressed == pressed &&
      other.hovered == hovered &&
      other.focused == focused;

  @override
  int get hashCode =>
      Object.hash(label, enabled, loading, pressed, hovered, focused);
}
