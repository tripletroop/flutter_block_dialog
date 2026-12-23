import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Shared base of [BlockDatePicker] and [BlockTimePicker]: a tappable tile
/// that shows the picked value and opens a picker.
abstract class PickerBlock<V> extends Block {
  /// Create a picker block.
  PickerBlock({
    V? initialValue,
    this.label,
    this.hintText,
    this.icon,
    this.isRequired = false,
    this.requiredMessage,
    this.onChanged,
    this.textStyle,
    bool enabled = true,
    required super.flex,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : _state = ValueNotifier((value: initialValue, enabled: enabled));

  /// Optional text shown above the value.
  final String? label;

  /// Text shown while nothing is picked.
  final String? hintText;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether [validate] fails while nothing is picked.
  final bool isRequired;

  /// Message returned by [validate] when [isRequired] and nothing is picked.
  final String? requiredMessage;

  /// Called after the user picks a value.
  final void Function(V value, BlockDialogController controller)? onChanged;

  /// Extra style for the tile text.
  final TextStyle? textStyle;

  final ValueNotifier<({V? value, bool enabled})> _state;

  /// The picked value, or null.
  V? get value => _state.value.value;

  /// Whether the user can open the picker.
  bool get enabled => _state.value.enabled;

  /// Set the value. Pass null to clear it.
  void setValue(V? value) {
    _state.value = (value: value, enabled: enabled);
  }

  /// Enable or disable the picker.
  void setEnabled(bool enabled) {
    _state.value = (value: value, enabled: enabled);
  }

  /// Open the picker. Returns the picked value, or null when canceled.
  @protected
  Future<V?> pick(BuildContext context);

  /// Text for [value].
  @protected
  String format(BuildContext context, V value);

  /// Default icon when [icon] is null.
  @protected
  IconData get defaultIcon;

  /// Default message for [requiredMessage].
  @protected
  String get defaultRequiredMessage;

  @override
  V? readValue() => value;

  @override
  String? validate() {
    if (isRequired && value == null) {
      return requiredMessage ?? defaultRequiredMessage;
    }
    return null;
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ValueListenableBuilder(
      valueListenable: _state,
      builder: (context, state, _) {
        final base = (configs.textStyle ?? const TextStyle()).merge(textStyle);
        final current = state.value;
        final text = current == null
            ? hintText ?? ''
            : format(context, current);
        final textColor = !state.enabled || current == null
            ? configs.disabledColor
            : null;
        return Material(
          color: Colors.transparent,
          child: ListTile(
            dense: true,
            enabled: state.enabled,
            leading: Icon(icon ?? defaultIcon),
            title: label == null ? null : Text(label!, style: base),
            subtitle: Text(
              text,
              style: base.merge(TextStyle(color: textColor)),
            ),
            onTap: () async {
              final picked = await pick(context);
              if (picked == null || isDisposed) return;
              setValue(picked);
              onChanged?.call(picked, controller);
            },
          ),
        );
      },
    );
  }
}

/// Date picker block. Its value is the picked [DateTime] (date only).
class BlockDatePicker extends PickerBlock<DateTime> {
  /// Create a date picker.
  BlockDatePicker({
    required this.firstDate,
    required this.lastDate,
    super.initialValue,
    this.formatter,
    super.label,
    super.hintText,
    super.icon,
    super.isRequired,
    super.requiredMessage,
    super.onChanged,
    super.textStyle,
    super.enabled,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(!firstDate.isAfter(lastDate));

  /// Earliest date that can be picked.
  final DateTime firstDate;

  /// Latest date that can be picked.
  final DateTime lastDate;

  /// Text for a date. Defaults to the locale's medium date format.
  final String Function(DateTime date)? formatter;

  @override
  Future<DateTime?> pick(BuildContext context) {
    final now = DateTime.now();
    final initial =
        value ??
        (now.isBefore(firstDate)
            ? firstDate
            : (now.isAfter(lastDate) ? lastDate : now));
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }

  @override
  String format(BuildContext context, DateTime value) =>
      formatter?.call(value) ??
      MaterialLocalizations.of(context).formatMediumDate(value);

  @override
  IconData get defaultIcon => Icons.calendar_today_outlined;

  @override
  String get defaultRequiredMessage => 'Please pick a date.';
}

/// Time picker block. Its value is the picked [TimeOfDay].
class BlockTimePicker extends PickerBlock<TimeOfDay> {
  /// Create a time picker.
  BlockTimePicker({
    super.initialValue,
    this.formatter,
    super.label,
    super.hintText,
    super.icon,
    super.isRequired,
    super.requiredMessage,
    super.onChanged,
    super.textStyle,
    super.enabled,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  });

  /// Text for a time. Defaults to the locale's format.
  final String Function(TimeOfDay time)? formatter;

  @override
  Future<TimeOfDay?> pick(BuildContext context) {
    return showTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
    );
  }

  @override
  String format(BuildContext context, TimeOfDay value) =>
      formatter?.call(value) ??
      MaterialLocalizations.of(context).formatTimeOfDay(value);

  @override
  IconData get defaultIcon => Icons.schedule_outlined;

  @override
  String get defaultRequiredMessage => 'Please pick a time.';
}
