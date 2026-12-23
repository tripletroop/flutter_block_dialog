import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Slider block that stores a number between [min] and [max].
class BlockSlider extends Block {
  /// Create a slider.
  BlockSlider({
    double? initialValue,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.title,
    this.valueLabelBuilder,
    this.showValue = true,
    this.onChanged,
    this.onChangeEnd,
    this.activeColor,
    this.textStyle,
    bool enabled = true,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(min < max, 'min must be less than max'),
       assert(
         initialValue == null || (initialValue >= min && initialValue <= max),
       ),
       _state = ValueNotifier((value: initialValue ?? min, enabled: enabled));

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Number of discrete steps, or null for a continuous slider.
  final int? divisions;

  /// Optional text above the slider.
  final String? title;

  /// Text of the current value. Defaults to the value with up to two
  /// decimals.
  final String Function(double value)? valueLabelBuilder;

  /// Whether to show the current value next to the [title].
  final bool showValue;

  /// Called while the user drags.
  final void Function(double value, BlockDialogController controller)?
  onChanged;

  /// Called when the user releases the slider.
  final void Function(double value, BlockDialogController controller)?
  onChangeEnd;

  /// Color of the active track.
  final Color? activeColor;

  /// Extra style for the title and value text.
  final TextStyle? textStyle;

  final ValueNotifier<({double value, bool enabled})> _state;

  /// The current value.
  double get value => _state.value.value;

  /// Whether the user can move the slider.
  bool get enabled => _state.value.enabled;

  /// Set the value; it is clamped to [min]..[max].
  void setValue(double value) {
    _state.value = (value: value.clamp(min, max), enabled: enabled);
  }

  /// Enable or disable the slider.
  void setEnabled(bool enabled) {
    _state.value = (value: value, enabled: enabled);
  }

  String _label(double value) =>
      valueLabelBuilder?.call(value) ??
      (value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : value.toStringAsFixed(2));

  @override
  double readValue() => value;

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
        final style = (configs.textStyle ?? const TextStyle())
            .merge(textStyle)
            .merge(
              state.enabled ? null : TextStyle(color: configs.disabledColor),
            );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null || showValue)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: style.merge(
                            const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    if (showValue) Text(_label(state.value), style: style),
                  ],
                ),
              ),
            Material(
              color: Colors.transparent,
              child: Slider(
                value: state.value,
                min: min,
                max: max,
                divisions: divisions,
                label: _label(state.value),
                activeColor: activeColor,
                semanticFormatterCallback: _label,
                onChanged: state.enabled
                    ? (value) {
                        setValue(value);
                        onChanged?.call(value, controller);
                      }
                    : null,
                onChangeEnd: state.enabled
                    ? (value) => onChangeEnd?.call(value, controller)
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}
