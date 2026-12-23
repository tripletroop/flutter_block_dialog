import 'dart:ui' as ui;

import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Called with the text of a [BlockTextField].
typedef BlockTextCallback = void Function(
  String value,
  BlockDialogController controller,
);

/// Text input block that stores the current text value.
///
/// Most parameters are forwarded to [TextField].
class BlockTextField extends Block {
  /// Create a text field.
  BlockTextField({
    super.flex = 1,
    super.override,
    super.minHeight,
    super.blockTag,
    super.visible,
    this.validator,
    this.hintText,
    String? initialText,
    this.keyboardType,
    this.focusNode,
    this.undoController,
    this.decoration,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.strutStyle,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    bool readOnly = false,
    this.showCursor,
    this.autofocus = false,
    this.obscuringCharacter = '*',
    this.obscureText = false,
    this.autocorrect = true,
    this.smartDashesType,
    this.smartQuotesType,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onTap,
    this.onTapAlwaysCalled = false,
    this.onEditingComplete,
    this.onSubmitted,
    this.onAppPrivateCommand,
    this.inputFormatters,
    bool enabled = true,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorOpacityAnimates,
    this.cursorColor,
    this.cursorErrorColor,
    this.selectionHeightStyle = ui.BoxHeightStyle.tight,
    this.selectionWidthStyle = ui.BoxWidthStyle.tight,
    this.keyboardAppearance,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.dragStartBehavior = DragStartBehavior.start,
    this.enableInteractiveSelection,
    this.selectionControls,
    this.onTapOutside,
    this.onTapUpOutside,
    this.mouseCursor,
    this.buildCounter,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints,
    this.contentInsertionConfiguration,
    this.clipBehavior = Clip.hardEdge,
    this.restorationId,
    this.stylusHandwritingEnabled = true,
    this.enableIMEPersonalizedLearning = true,
    this.contextMenuBuilder = _defaultContextMenuBuilder,
    this.canRequestFocus = true,
    this.spellCheckConfiguration,
    this.magnifierConfiguration,
  }) : editingController = TextEditingController(text: initialText),
       _ownedFocusNode = focusNode == null ? FocusNode() : null,
       _notifier = ValueNotifier(
         _TextFieldState(readOnly: readOnly, enabled: enabled),
       );

  static Widget _defaultContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    return AdaptiveTextSelectionToolbar.editableText(
      editableTextState: editableTextState,
    );
  }

  /// The controller holding the text. Owned and disposed by this block.
  final TextEditingController editingController;

  /// Checks the text when [BlockDialogController.validate] runs.
  /// Return an error message, or null when the text is valid. The message
  /// is shown under the field.
  final String? Function(String value)? validator;

  /// Placeholder text. Also used when a custom [decoration] has no hint.
  final String? hintText;

  /// Input keyboard type.
  final TextInputType? keyboardType;

  /// Optional focus node. The caller owns it. When null, the block creates
  /// and disposes its own node, so [focus] and [unfocus] always work.
  final FocusNode? focusNode;

  final FocusNode? _ownedFocusNode;

  /// The focus node used by the field.
  FocusNode get effectiveFocusNode => focusNode ?? _ownedFocusNode!;

  /// Forwarded to [TextField.undoController].
  final UndoHistoryController? undoController;

  /// Forwarded to [TextField.decoration].
  final InputDecoration? decoration;

  /// Forwarded to [TextField.textInputAction].
  final TextInputAction? textInputAction;

  /// Forwarded to [TextField.textCapitalization].
  final TextCapitalization textCapitalization;

  /// Forwarded to [TextField.style].
  final TextStyle? style;

  /// Forwarded to [TextField.strutStyle].
  final StrutStyle? strutStyle;

  /// Forwarded to [TextField.textAlign].
  final TextAlign textAlign;

  /// Forwarded to [TextField.textAlignVertical].
  final TextAlignVertical? textAlignVertical;

  /// Forwarded to [TextField.textDirection].
  final TextDirection? textDirection;

  /// Forwarded to [TextField.showCursor].
  final bool? showCursor;

  /// Forwarded to [TextField.autofocus].
  final bool autofocus;

  /// Forwarded to [TextField.obscuringCharacter].
  final String obscuringCharacter;

  /// Forwarded to [TextField.obscureText].
  final bool obscureText;

  /// Forwarded to [TextField.autocorrect].
  final bool autocorrect;

  /// Forwarded to [TextField.smartDashesType].
  final SmartDashesType? smartDashesType;

  /// Forwarded to [TextField.smartQuotesType].
  final SmartQuotesType? smartQuotesType;

  /// Forwarded to [TextField.enableSuggestions].
  final bool enableSuggestions;

  /// Forwarded to [TextField.maxLines].
  final int? maxLines;

  /// Forwarded to [TextField.minLines].
  final int? minLines;

  /// Forwarded to [TextField.expands].
  final bool expands;

  /// Forwarded to [TextField.maxLength].
  final int? maxLength;

  /// Forwarded to [TextField.maxLengthEnforcement].
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Forwarded to [TextField.onChanged].
  final BlockTextCallback? onChanged;

  /// Forwarded to [TextField.onTap].
  final GestureTapCallback? onTap;

  /// Forwarded to [TextField.onTapAlwaysCalled].
  final bool onTapAlwaysCalled;

  /// Forwarded to [TextField.onEditingComplete].
  final void Function(BlockDialogController controller)? onEditingComplete;

  /// Forwarded to [TextField.onSubmitted].
  final BlockTextCallback? onSubmitted;

  /// Forwarded to [TextField.onAppPrivateCommand].
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// Forwarded to [TextField.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// Forwarded to [TextField.cursorWidth].
  final double cursorWidth;

  /// Forwarded to [TextField.cursorHeight].
  final double? cursorHeight;

  /// Forwarded to [TextField.cursorRadius].
  final Radius? cursorRadius;

  /// Forwarded to [TextField.cursorOpacityAnimates].
  final bool? cursorOpacityAnimates;

  /// Forwarded to [TextField.cursorColor].
  final Color? cursorColor;

  /// Forwarded to [TextField.cursorErrorColor].
  final Color? cursorErrorColor;

  /// Forwarded to [TextField.selectionHeightStyle].
  final ui.BoxHeightStyle selectionHeightStyle;

  /// Forwarded to [TextField.selectionWidthStyle].
  final ui.BoxWidthStyle selectionWidthStyle;

  /// Forwarded to [TextField.keyboardAppearance].
  final Brightness? keyboardAppearance;

  /// Forwarded to [TextField.scrollPadding].
  final EdgeInsets scrollPadding;

  /// Forwarded to [TextField.dragStartBehavior].
  final DragStartBehavior dragStartBehavior;

  /// Forwarded to [TextField.enableInteractiveSelection].
  final bool? enableInteractiveSelection;

  /// Forwarded to [TextField.selectionControls].
  final TextSelectionControls? selectionControls;

  /// Forwarded to [TextField.onTapOutside].
  final TapRegionCallback? onTapOutside;

  /// Forwarded to [TextField.onTapUpOutside].
  final TapRegionUpCallback? onTapUpOutside;

  /// Forwarded to [TextField.mouseCursor].
  final MouseCursor? mouseCursor;

  /// Forwarded to [TextField.buildCounter].
  final InputCounterWidgetBuilder? buildCounter;

  /// Forwarded to [TextField.scrollController].
  final ScrollController? scrollController;

  /// Forwarded to [TextField.scrollPhysics].
  final ScrollPhysics? scrollPhysics;

  /// Forwarded to [TextField.autofillHints].
  final Iterable<String>? autofillHints;

  /// Forwarded to [TextField.contentInsertionConfiguration].
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// Forwarded to [TextField.clipBehavior].
  final Clip clipBehavior;

  /// Forwarded to [TextField.restorationId].
  final String? restorationId;

  /// Forwarded to [TextField.stylusHandwritingEnabled].
  final bool stylusHandwritingEnabled;

  /// Forwarded to [TextField.enableIMEPersonalizedLearning].
  final bool enableIMEPersonalizedLearning;

  /// Forwarded to [TextField.contextMenuBuilder].
  final EditableTextContextMenuBuilder contextMenuBuilder;

  /// Forwarded to [TextField.canRequestFocus].
  final bool canRequestFocus;

  /// Forwarded to [TextField.spellCheckConfiguration].
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// Forwarded to [TextField.magnifierConfiguration].
  final TextMagnifierConfiguration? magnifierConfiguration;

  final ValueNotifier<_TextFieldState> _notifier;

  /// Current text value.
  String get text => editingController.text;

  /// Update the text at runtime.
  void setText(String value) {
    if (editingController.text == value) return;
    editingController.text = value;
  }

  /// Append [value] to the current text.
  void appendText(String value) {
    editingController.text += value;
  }

  /// Clear the input field.
  void clear() {
    editingController.clear();
  }

  /// Current read-only state.
  bool get readOnly => _notifier.value.readOnly;

  /// Set read-only state at runtime.
  void setReadOnly(bool value) {
    if (_notifier.value.readOnly == value) return;
    _notifier.value = _notifier.value.copyWith(readOnly: value);
  }

  /// Current error text.
  String? get errorText => _notifier.value.errorText;

  /// Current enabled state.
  bool get enabled => _notifier.value.enabled;

  /// Set enabled state at runtime.
  void setEnabled(bool value) {
    if (_notifier.value.enabled == value) return;
    _notifier.value = _notifier.value.copyWith(enabled: value);
  }

  /// Show [errorText] under the field. Pass null to clear it.
  void setErrorText(String? errorText) {
    if (isDisposed || this.errorText == errorText) return;
    _notifier.value = _notifier.value.copyWith(
      errorText: errorText,
      clearErrorText: errorText == null,
    );
  }

  /// Focus this input field.
  void focus() {
    effectiveFocusNode.requestFocus();
  }

  /// Unfocus this input field.
  void unfocus() {
    effectiveFocusNode.unfocus();
  }

  /// Returns the current text value.
  @override
  String readValue() => editingController.text;

  @override
  String? validate() {
    final error = validator?.call(editingController.text);
    setErrorText(error);
    return error;
  }

  @override
  void dispose() {
    editingController.dispose();
    _ownedFocusNode?.dispose();
    _notifier.dispose();
    super.dispose();
  }

  InputDecoration _decoration(_TextFieldState state) {
    final custom = decoration;
    if (custom == null) {
      return InputDecoration(
        hintText: hintText,
        border: InputBorder.none,
        errorText: state.errorText,
        isDense: true,
        contentPadding: const EdgeInsets.all(8.0),
      );
    }
    return custom.copyWith(
      hintText: custom.hintText ?? hintText,
      errorText: state.errorText ?? custom.errorText,
    );
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ValueListenableBuilder<_TextFieldState>(
      valueListenable: _notifier,
      builder: (context, changeableValues, _) {
        return TextField(
          controller: editingController,
          focusNode: effectiveFocusNode,
          undoController: undoController,
          decoration: _decoration(changeableValues),
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          style: (configs.textStyle ?? const TextStyle()).merge(
            TextStyle(
              color: changeableValues.enabled ? null : configs.disabledColor,
            ).merge(style),
          ),
          strutStyle: strutStyle,
          textAlign: textAlign,
          textAlignVertical: textAlignVertical,
          textDirection: textDirection,
          readOnly: changeableValues.readOnly,
          showCursor: showCursor,
          autofocus: autofocus,
          obscuringCharacter: obscuringCharacter,
          obscureText: obscureText,
          autocorrect: autocorrect,
          smartDashesType: smartDashesType,
          smartQuotesType: smartQuotesType,
          enableSuggestions: enableSuggestions,
          maxLines: maxLines,
          minLines: minLines,
          expands: expands,
          maxLength: maxLength,
          maxLengthEnforcement: maxLengthEnforcement,
          onChanged: (value) {
            setErrorText(null);
            onChanged?.call(value, controller);
          },
          onTap: onTap,
          onTapAlwaysCalled: onTapAlwaysCalled,
          onEditingComplete: () => onEditingComplete?.call(controller),
          onSubmitted: (value) => onSubmitted?.call(value, controller),
          onAppPrivateCommand: onAppPrivateCommand,
          inputFormatters: inputFormatters,
          enabled: changeableValues.enabled,
          cursorWidth: cursorWidth,
          cursorHeight: cursorHeight,
          cursorRadius: cursorRadius,
          cursorOpacityAnimates: cursorOpacityAnimates,
          cursorColor: cursorColor,
          cursorErrorColor: cursorErrorColor,
          selectionHeightStyle: selectionHeightStyle,
          selectionWidthStyle: selectionWidthStyle,
          keyboardAppearance: keyboardAppearance,
          scrollPadding: scrollPadding,
          dragStartBehavior: dragStartBehavior,
          enableInteractiveSelection: enableInteractiveSelection,
          selectionControls: selectionControls,
          onTapOutside: onTapOutside,
          onTapUpOutside: onTapUpOutside,
          mouseCursor: mouseCursor,
          buildCounter: buildCounter,
          scrollController: scrollController,
          scrollPhysics: scrollPhysics,
          autofillHints: autofillHints,
          contentInsertionConfiguration: contentInsertionConfiguration,
          clipBehavior: clipBehavior,
          restorationId: restorationId,
          stylusHandwritingEnabled: stylusHandwritingEnabled,
          enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
          contextMenuBuilder: contextMenuBuilder,
          canRequestFocus: canRequestFocus,
          spellCheckConfiguration: spellCheckConfiguration,
          magnifierConfiguration: magnifierConfiguration,
        );
      },
    );
  }
}

class _TextFieldState {
  const _TextFieldState({
    required this.readOnly,
    required this.enabled,
    this.errorText,
  });

  /// Forwarded to [TextField.readOnly].
  final bool readOnly;

  /// Forwarded to [TextField.enabled].
  final bool enabled;

  /// Forwarded to [TextField.errorText].
  final String? errorText;

  _TextFieldState copyWith({
    bool? readOnly,
    bool? enabled,
    String? errorText,
    bool clearErrorText = false,
  }) {
    return _TextFieldState(
      readOnly: readOnly ?? this.readOnly,
      enabled: enabled ?? this.enabled,
      errorText: clearErrorText ? null : (errorText ?? this.errorText),
    );
  }
}
