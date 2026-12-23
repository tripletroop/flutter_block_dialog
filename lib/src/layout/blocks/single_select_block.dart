import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the widget of one option of a selection block.
typedef BlockOptionBuilder<T> = Widget Function(
  T option,
  bool selected,
  DialogConfig configs,
  BlockDialogController controller,
);

/// Builds the title of a selection block. Called even when the title is
/// null, so it must handle null (e.g. return `SizedBox.shrink()`).
typedef BlockTitleBuilder = Widget Function(
  String? title,
  DialogConfig configs,
  BlockDialogController controller,
);

/// Called when the user picks an option.
typedef BlockValueChanged<T> = void Function(
  T value,
  BlockDialogController controller,
);

/// Current state of a [SingleSelectBlock].
@immutable
class SingleSelectState<T> {
  /// Create a state.
  const SingleSelectState({
    this.value,
    this.title,
    this.disabledOptions = const {},
  });

  /// The selected option, or null.
  final T? value;

  /// The title shown above the options, or null.
  final String? title;

  /// Options that cannot be selected.
  final Set<T> disabledOptions;

  /// Copy this state. Use [clearValue] / [clearTitle] to set null.
  SingleSelectState<T> copyWith({
    T? value,
    bool clearValue = false,
    String? title,
    bool clearTitle = false,
    Set<T>? disabledOptions,
  }) {
    return SingleSelectState<T>(
      value: clearValue ? null : (value ?? this.value),
      title: clearTitle ? null : (title ?? this.title),
      disabledOptions: disabledOptions ?? this.disabledOptions,
    );
  }
}

/// Shared base of [BlockRadioGroup] and [BlockDropdown]: a block that keeps
/// one selected value of type [T] out of a list of [options].
abstract class SingleSelectBlock<T> extends Block {
  /// Create a single-selection block.
  SingleSelectBlock({
    required List<T> options,
    T? initialValue,
    String? title,
    this.onChanged,
    this.itemBuilder,
    this.labelBuilder,
    this.titleBuilder,
    this.titleStyle,
    this.titlePadding = const EdgeInsets.fromLTRB(12, 0, 12, 4),
    this.textStyle,
    this.selectedStyle,
    this.isRequired = false,
    this.requiredMessage,
    required super.flex,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(
         initialValue == null || options.contains(initialValue),
         'initialValue must be one of the options or null',
       ),
       options = List<T>.unmodifiable(options),
       _state = ValueNotifier(
         SingleSelectState<T>(value: initialValue, title: title),
       );

  /// Options to choose from.
  final List<T> options;

  /// Called after the user picks an option.
  final BlockValueChanged<T?>? onChanged;

  /// Custom widget for an option.
  final BlockOptionBuilder<T>? itemBuilder;

  /// Text for an option when [itemBuilder] is not provided.
  /// Defaults to `option.toString()`.
  final String Function(T option)? labelBuilder;

  /// Optional custom title widget; takes precedence over the built-in title
  /// text. Always called, even when the current title is null.
  final BlockTitleBuilder? titleBuilder;

  /// Extra style for the built-in title.
  final TextStyle? titleStyle;

  /// Padding around the built-in title.
  final EdgeInsetsGeometry titlePadding;

  /// Extra style for every option label.
  final TextStyle? textStyle;

  /// Extra style for the label of the selected option.
  final TextStyle? selectedStyle;

  /// Whether [validate] fails while nothing is selected.
  final bool isRequired;

  /// Message returned by [validate] when [isRequired] and nothing is
  /// selected.
  final String? requiredMessage;

  final ValueNotifier<SingleSelectState<T>> _state;

  /// The current state, for subclasses.
  @protected
  ValueListenable<SingleSelectState<T>> get state => _state;

  /// Current selected value.
  T? get selectedValue => _state.value.value;

  /// Current title shown above the options, or null if none.
  String? get title => _state.value.title;

  /// Update the selected value. Pass null to clear the selection.
  ///
  /// Returns false when [value] is not an enabled option.
  bool setSelectedValue(T? value) {
    if (value != null && !options.contains(value)) return false;
    if (value != null && _state.value.disabledOptions.contains(value)) {
      return false;
    }
    if (_state.value.value == value) return true;
    _state.value = _state.value.copyWith(
      value: value,
      clearValue: value == null,
    );
    return true;
  }

  /// [setSelectedValue] for a value whose type is only known at runtime.
  /// Returns false when [value] is not a [T].
  bool trySetSelectedValue(Object? value) {
    if (value != null && value is! T) return false;
    return setSelectedValue(value as T?);
  }

  /// Update the title. Pass null to remove it.
  void setTitle(String? title) {
    if (_state.value.title == title) return;
    _state.value = _state.value.copyWith(
      title: title,
      clearTitle: title == null,
    );
  }

  /// Enable or disable a specific option.
  /// Returns false when [option] is not one of the options.
  bool setOptionEnabled(T option, bool enabled) {
    if (!options.contains(option)) return false;
    final current = _state.value.disabledOptions;
    if (enabled != current.contains(option)) return true;
    final next = Set<T>.of(current);
    enabled ? next.remove(option) : next.add(option);
    _state.value = _state.value.copyWith(disabledOptions: next);
    return true;
  }

  /// [setOptionEnabled] for an option whose type is only known at runtime.
  bool trySetOptionEnabled(Object? option, bool enabled) {
    if (option is! T) return false;
    return setOptionEnabled(option, enabled);
  }

  /// Whether a specific option is currently enabled.
  bool isOptionEnabled(T option) {
    if (!options.contains(option)) return false;
    return !_state.value.disabledOptions.contains(option);
  }

  /// Returns the currently selected value.
  @override
  T? readValue() => selectedValue;

  @override
  String? validate() {
    if (isRequired && selectedValue == null) {
      return requiredMessage ?? 'Please choose an option.';
    }
    return null;
  }

  /// Apply a selection made by the user.
  @protected
  void handleUserSelection(T? value, BlockDialogController controller) {
    if (value != null && _state.value.disabledOptions.contains(value)) {
      return;
    }
    setSelectedValue(value);
    onChanged?.call(value, controller);
  }

  /// The text of [option].
  @protected
  String labelFor(T option) => labelBuilder?.call(option) ?? option.toString();

  /// The style of an option label.
  @protected
  TextStyle optionTextStyle(
    DialogConfig configs, {
    required bool selected,
    required bool enabled,
    TextStyle? base,
  }) {
    return (base ?? const TextStyle())
        .merge(configs.textStyle)
        .merge(
          TextStyle(
            fontWeight: selected ? FontWeight.bold : null,
            color: enabled ? null : configs.disabledColor,
          ),
        )
        .merge(textStyle)
        .merge(selected ? selectedStyle : null);
  }

  /// The title widget, or null when there is nothing to show.
  @protected
  Widget? buildTitle(
    BuildContext context,
    SingleSelectState<T> state,
    DialogConfig configs,
    BlockDialogController controller,
  ) {
    final builder = titleBuilder;
    if (builder != null) return builder(state.title, configs, controller);
    final title = state.title;
    if (title == null) return null;
    return Padding(
      padding: titlePadding,
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: DefaultTextStyle.of(context).style
              .merge(configs.textStyle)
              .merge(const TextStyle(fontWeight: FontWeight.w600))
              .merge(titleStyle),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }
}
