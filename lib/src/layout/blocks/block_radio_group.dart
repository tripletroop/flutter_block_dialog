import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/single_select_block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Radio group block that stores a single selected value of type [T].
class BlockRadioGroup<T> extends SingleSelectBlock<T> {
  /// Create a radio group with at least two [options].
  BlockRadioGroup({
    required super.options,
    super.initialValue,
    super.onChanged,
    super.itemBuilder,
    super.labelBuilder,
    this.mouseCursor,
    this.activeColor,
    this.fillColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity = VisualDensity.compact,
    this.focusNodeBuilder,
    this.autofocus = false,
    this.tileColor,
    this.selectedTileColor,
    this.enableFeedback,
    this.isThreeLine = false,
    this.dense = true,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.shape,
    this.controlAffinity = ListTileControlAffinity.platform,
    this.tileTitleAlignment,
    super.textStyle,
    super.selectedStyle,
    super.title,
    super.titleBuilder,
    super.titleStyle,
    super.titlePadding,
    super.isRequired,
    super.requiredMessage,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(options.length > 1, 'options must contain at least 2 elements'),
       _autofocusTarget = autofocus ? (initialValue ?? options.first) : null;

  /// Optional mouse cursor for the radio tile.
  final MouseCursor? mouseCursor;

  /// Optional active color for selected radio.
  final Color? activeColor;

  /// Optional fill color based on widget state.
  final WidgetStateProperty<Color?>? fillColor;

  /// Optional hover color.
  final Color? hoverColor;

  /// Optional overlay color based on widget state.
  final WidgetStateProperty<Color?>? overlayColor;

  /// Optional splash radius.
  final double? splashRadius;

  /// Optional tap target size behavior.
  final MaterialTapTargetSize? materialTapTargetSize;

  /// Optional visual density.
  final VisualDensity? visualDensity;

  /// Returns the [FocusNode] for an option's tile.
  ///
  /// Must return the same instance for the same option on every call
  /// (e.g. from a map the caller owns). The caller is responsible for
  /// disposing the nodes.
  final FocusNode Function(T option)? focusNodeBuilder;

  /// Whether the group should request focus when first shown.
  ///
  /// Focus goes to the option matching `initialValue`, or the first option
  /// if no initial value is given. The target is fixed at construction and
  /// does not follow later selection changes.
  final bool autofocus;

  final T? _autofocusTarget;

  /// Optional tile background color.
  final Color? tileColor;

  /// Optional selected tile background color.
  final Color? selectedTileColor;

  /// Optional haptic/acoustic feedback behavior.
  final bool? enableFeedback;

  /// Whether subtitle takes up three lines of height.
  final bool isThreeLine;

  /// Optional dense layout flag.
  final bool? dense;

  /// Optional padding around tile content.
  final EdgeInsetsGeometry? contentPadding;

  /// Optional tile shape.
  final ShapeBorder? shape;

  /// Control position relative to title.
  final ListTileControlAffinity controlAffinity;

  /// Optional title vertical alignment inside tile.
  final ListTileTitleAlignment? tileTitleAlignment;

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ValueListenableBuilder<SingleSelectState<T>>(
      valueListenable: state,
      builder: (context, current, _) {
        final title = buildTitle(context, current, configs, controller);
        return RadioGroup<T>(
          groupValue: current.value,
          onChanged: (value) => handleUserSelection(value, controller),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ?title,
              for (final option in options)
                _buildTile(option, current, configs, controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTile(
    T option,
    SingleSelectState<T> current,
    DialogConfig configs,
    BlockDialogController controller,
  ) {
    final selected = option == current.value;
    final enabled = !current.disabledOptions.contains(option);
    final builder = itemBuilder;
    return Material(
      color: Colors.transparent,
      child: RadioListTile<T>(
        value: option,
        enabled: enabled,
        mouseCursor: mouseCursor,
        activeColor: activeColor,
        fillColor: fillColor,
        hoverColor: hoverColor,
        overlayColor: overlayColor,
        splashRadius: splashRadius,
        materialTapTargetSize: materialTapTargetSize,
        visualDensity: visualDensity,
        focusNode: focusNodeBuilder?.call(option),
        autofocus: autofocus && option == _autofocusTarget,
        tileColor: tileColor,
        selectedTileColor: selectedTileColor,
        enableFeedback: enableFeedback,
        isThreeLine: isThreeLine,
        dense: dense,
        contentPadding: contentPadding,
        shape: shape,
        controlAffinity: controlAffinity,
        titleAlignment: tileTitleAlignment,
        title: builder != null
            ? builder(option, selected, configs, controller)
            : Text(
                labelFor(option),
                style: optionTextStyle(
                  configs,
                  selected: selected,
                  enabled: enabled,
                ),
              ),
      ),
    );
  }
}
