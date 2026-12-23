import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// On/off switch block that stores a boolean value.
class BlockSwitch extends Block {
  /// Create a switch labelled [label].
  BlockSwitch({
    required this.label,
    bool initialValue = false,
    bool enabled = true,
    this.subtitle,
    this.onChanged,
    this.activeColor,
    this.dense = true,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.controlAffinity = ListTileControlAffinity.trailing,
    this.textStyle,
    this.isRequired = false,
    this.requiredMessage,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : _state = ValueNotifier((value: initialValue, enabled: enabled));

  /// Text next to the switch.
  final String label;

  /// Optional second line under [label].
  final String? subtitle;

  /// Called after the user flips the switch.
  final void Function(bool value, BlockDialogController controller)? onChanged;

  /// Color of the switch when on.
  final Color? activeColor;

  /// Whether the tile is dense.
  final bool dense;

  /// Padding inside the tile.
  final EdgeInsetsGeometry contentPadding;

  /// Where the switch sits relative to the label.
  final ListTileControlAffinity controlAffinity;

  /// Extra style for [label].
  final TextStyle? textStyle;

  /// Whether [validate] fails while the switch is off.
  final bool isRequired;

  /// Message returned by [validate] when [isRequired] and off.
  final String? requiredMessage;

  final ValueNotifier<({bool value, bool enabled})> _state;

  /// Whether the switch is on.
  bool get value => _state.value.value;

  /// Whether the user can flip the switch.
  bool get enabled => _state.value.enabled;

  /// Turn the switch on or off.
  void setValue(bool value) {
    _state.value = (value: value, enabled: enabled);
  }

  /// Flip the switch.
  void toggle() => setValue(!value);

  /// Enable or disable the switch.
  void setEnabled(bool enabled) {
    _state.value = (value: value, enabled: enabled);
  }

  @override
  bool readValue() => value;

  @override
  String? validate() {
    if (isRequired && !value) {
      return requiredMessage ?? 'Please turn on "$label".';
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
        final style = (configs.textStyle ?? const TextStyle())
            .merge(textStyle)
            .merge(
              state.enabled ? null : TextStyle(color: configs.disabledColor),
            );
        return Material(
          color: Colors.transparent,
          child: SwitchListTile(
            value: state.value,
            onChanged: state.enabled
                ? (value) {
                    setValue(value);
                    onChanged?.call(value, controller);
                  }
                : null,
            activeThumbColor: activeColor,
            dense: dense,
            contentPadding: contentPadding,
            controlAffinity: controlAffinity,
            title: Text(label, style: style),
            subtitle: subtitle == null ? null : Text(subtitle!),
          ),
        );
      },
    );
  }
}
