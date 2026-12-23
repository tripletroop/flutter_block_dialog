import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Checkbox block that stores a boolean value (or null when [tristate]).
///
/// Most parameters are forwarded to [CheckboxListTile].
class BlockCheckbox extends Block {
  /// Create a checkbox. Either [label] or [title] must be given.
  BlockCheckbox({
    this.label,
    this.onChanged,
    this.mouseCursor,
    this.activeColor,
    this.fillColor,
    this.checkColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.shape,
    this.side,
    this.isError = false,
    bool enabled = true,
    this.tileColor,
    this.title,
    this.subtitle,
    this.isThreeLine,
    this.dense = true,
    this.secondary,
    this.selected = false,
    this.controlAffinity = ListTileControlAffinity.leading,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.tristate = false,
    this.checkboxShape,
    this.selectedTileColor,
    this.onFocusChange,
    this.enableFeedback,
    this.horizontalTitleGap,
    this.minVerticalPadding,
    this.minLeadingWidth,
    this.minTileHeight,
    this.checkboxSemanticLabel,
    this.checkboxScaleFactor = 1.0,
    this.titleAlignment,
    this.internalAddSemanticForOnTap = false,
    this.textStyle,
    this.isRequired = false,
    this.requiredMessage,
    super.override,
    super.blockTag,
    bool? initialValue = false,
    super.flex = 1,
    super.minHeight,
    super.visible,
  }) : _notifier = ValueNotifier(
         _CheckboxState(value: initialValue, enabled: enabled),
       ),
       assert(
         tristate || initialValue != null,
         'initialValue cannot be null when tristate is false',
       ),
       assert(
         title != null || label != null,
         'Either title or label must be provided',
       );

  /// Text shown next to the checkbox when [title] is not given.
  final String? label;

  /// Called after the user changes the value.
  final void Function(bool? value, BlockDialogController controller)? onChanged;

  /// Whether [validate] fails while the box is not checked (for example
  /// "I accept the terms").
  final bool isRequired;

  /// Message returned by [validate] when [isRequired] and not checked.
  final String? requiredMessage;

  /// Forwarded to [CheckboxListTile.mouseCursor].
  final MouseCursor? mouseCursor;

  /// Forwarded to [CheckboxListTile.activeColor].
  final Color? activeColor;

  /// Forwarded to [CheckboxListTile.fillColor].
  final WidgetStateProperty<Color?>? fillColor;

  /// Forwarded to [CheckboxListTile.checkColor].
  final Color? checkColor;

  /// Forwarded to [CheckboxListTile.hoverColor].
  final Color? hoverColor;

  /// Forwarded to [CheckboxListTile.overlayColor].
  final WidgetStateProperty<Color?>? overlayColor;

  /// Forwarded to [CheckboxListTile.splashRadius].
  final double? splashRadius;

  /// Forwarded to [CheckboxListTile.materialTapTargetSize].
  final MaterialTapTargetSize? materialTapTargetSize;

  /// Forwarded to [CheckboxListTile.visualDensity].
  final VisualDensity? visualDensity;

  /// Forwarded to [CheckboxListTile.focusNode].
  final FocusNode? focusNode;

  /// Forwarded to [CheckboxListTile.autofocus].
  final bool autofocus;

  /// Forwarded to [CheckboxListTile.shape].
  final ShapeBorder? shape;

  /// Forwarded to [CheckboxListTile.side].
  final BorderSide? side;

  /// Forwarded to [CheckboxListTile.isError].
  final bool isError;

  /// Forwarded to [CheckboxListTile.tileColor].
  final Color? tileColor;

  /// Forwarded to [CheckboxListTile.title].
  final Widget? title;

  /// Forwarded to [CheckboxListTile.subtitle].
  final Widget? subtitle;

  /// Forwarded to [CheckboxListTile.isThreeLine].
  final bool? isThreeLine;

  /// Forwarded to [CheckboxListTile.dense].
  final bool? dense;

  /// Forwarded to [CheckboxListTile.secondary].
  final Widget? secondary;

  /// Forwarded to [CheckboxListTile.selected].
  final bool selected;

  /// Forwarded to [CheckboxListTile.controlAffinity].
  final ListTileControlAffinity? controlAffinity;

  /// Forwarded to [CheckboxListTile.contentPadding].
  final EdgeInsetsGeometry? contentPadding;

  /// Forwarded to [CheckboxListTile.tristate].
  final bool tristate;

  /// Forwarded to [CheckboxListTile.checkboxShape].
  final OutlinedBorder? checkboxShape;

  /// Forwarded to [CheckboxListTile.selectedTileColor].
  final Color? selectedTileColor;

  /// Forwarded to [CheckboxListTile.onFocusChange].
  final ValueChanged<bool>? onFocusChange;

  /// Forwarded to [CheckboxListTile.enableFeedback].
  final bool? enableFeedback;

  /// Forwarded to [CheckboxListTile.horizontalTitleGap].
  final double? horizontalTitleGap;

  /// Forwarded to [CheckboxListTile.minVerticalPadding].
  final double? minVerticalPadding;

  /// Forwarded to [CheckboxListTile.minLeadingWidth].
  final double? minLeadingWidth;

  /// Forwarded to [CheckboxListTile.minTileHeight].
  final double? minTileHeight;

  /// Forwarded to [CheckboxListTile.checkboxSemanticLabel].
  final String? checkboxSemanticLabel;

  /// Forwarded to [CheckboxListTile.checkboxScaleFactor].
  final double checkboxScaleFactor;

  /// Forwarded to [CheckboxListTile.titleAlignment].
  final ListTileTitleAlignment? titleAlignment;

  /// Forwarded to [CheckboxListTile.internalAddSemanticForOnTap].
  final bool internalAddSemanticForOnTap;

  /// Extra style for the [label] text.
  final TextStyle? textStyle;

  final ValueNotifier<_CheckboxState> _notifier;

  /// Current checked value. Null only when [tristate].
  bool? get value => _notifier.value.value;

  /// Whether the checkbox can be changed by the user.
  bool get enabled => _notifier.value.enabled;

  /// Update the checked value. Null is ignored unless [tristate].
  void setValue(bool? value) {
    if (!tristate && value == null) return;
    if (_notifier.value.value == value) return;
    _notifier.value = _notifier.value.copyWith(
      value: value,
      clearValue: value == null,
      invalid: false,
    );
  }

  /// Toggle the checked value and notify listeners.
  void toggleValue() {
    setValue(!(value ?? false));
  }

  /// Enable or disable this checkbox.
  void setEnabled(bool value) {
    if (_notifier.value.enabled == value) return;
    _notifier.value = _notifier.value.copyWith(enabled: value);
  }

  /// Returns the current checked state.
  @override
  bool? readValue() => _notifier.value.value;

  @override
  String? validate() {
    if (isRequired && value != true) {
      _notifier.value = _notifier.value.copyWith(invalid: true);
      return requiredMessage ?? 'Please check "${label ?? 'this box'}".';
    }
    return null;
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ValueListenableBuilder<_CheckboxState>(
      valueListenable: _notifier,
      builder: (context, changeableValues, _) {
        return Material(
          color: Colors.transparent,
          child: CheckboxListTile(
            value: changeableValues.value,
            onChanged: (v) {
              setValue(v);
              onChanged?.call(v, controller);
            },
            mouseCursor: mouseCursor,
            activeColor: activeColor,
            fillColor: fillColor,
            checkColor: checkColor,
            hoverColor: hoverColor,
            overlayColor: overlayColor,
            splashRadius: splashRadius,
            materialTapTargetSize: materialTapTargetSize,
            visualDensity: visualDensity,
            focusNode: focusNode,
            autofocus: autofocus,
            shape: shape,
            side: side,
            isError: isError || changeableValues.invalid,
            enabled: changeableValues.enabled,
            tileColor: tileColor,
            title:
                title ??
                Text(
                  label!,
                  style: (configs.textStyle ?? const TextStyle()).merge(
                    TextStyle(
                      color: changeableValues.enabled
                          ? null
                          : configs.disabledColor,
                    ).merge(textStyle),
                  ),
                ),
            subtitle: subtitle,
            isThreeLine: isThreeLine,
            dense: dense,
            secondary: secondary,
            selected: selected,
            controlAffinity: controlAffinity,
            contentPadding: contentPadding,
            tristate: tristate,
            checkboxShape: checkboxShape,
            selectedTileColor: selectedTileColor,
            onFocusChange: onFocusChange,
            enableFeedback: enableFeedback,
            horizontalTitleGap: horizontalTitleGap,
            minVerticalPadding: minVerticalPadding,
            minLeadingWidth: minLeadingWidth,
            minTileHeight: minTileHeight,
            checkboxSemanticLabel: checkboxSemanticLabel,
            checkboxScaleFactor: checkboxScaleFactor,
            titleAlignment: titleAlignment,
            internalAddSemanticForOnTap: internalAddSemanticForOnTap,
          ),
        );
      },
    );
  }
}

class _CheckboxState {
  const _CheckboxState({
    required this.value,
    required this.enabled,
    this.invalid = false,
  });

  // Null when tristate.

  /// Forwarded to [CheckboxListTile.value].
  final bool? value;

  /// Forwarded to [CheckboxListTile.enabled].
  final bool enabled;
  // Set when validation failed; cleared on the next change.

  /// Forwarded to [CheckboxListTile.invalid].
  final bool invalid;

  _CheckboxState copyWith({
    bool? value,
    bool clearValue = false,
    bool? enabled,
    bool? invalid,
  }) {
    return _CheckboxState(
      value: clearValue ? null : (value ?? this.value),
      enabled: enabled ?? this.enabled,
      invalid: invalid ?? this.invalid,
    );
  }
}
