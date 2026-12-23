import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/single_select_block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Dropdown block that stores a single selected value of type [T].
class BlockDropdown<T> extends SingleSelectBlock<T> {
  /// Create a dropdown with at least one option.
  BlockDropdown({
    required super.options,
    super.initialValue,
    super.onChanged,
    super.itemBuilder,
    super.labelBuilder,
    this.hintText,
    this.hintStyle,
    super.title,
    super.titleBuilder,
    super.titleStyle,
    super.titlePadding,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.isExpanded = true,
    this.isDense = true,
    this.icon,
    this.iconEnabledColor,
    this.iconDisabledColor,
    this.iconSize = 24.0,
    this.dropdownColor,
    this.buttonBorderRadius,
    this.elevation = 8,
    this.menuMaxHeight,
    this.itemHeight = kMinInteractiveDimension,
    this.underline,
    this.focusColor,
    this.enableFeedback,
    this.focusNode,
    this.autofocus = false,
    super.textStyle,
    super.selectedStyle,
    super.isRequired,
    super.requiredMessage,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(options.isNotEmpty, 'options must contain at least 1 element');

  /// Text shown when nothing is selected.
  final String? hintText;

  /// Extra style for [hintText].
  final TextStyle? hintStyle;

  /// Padding around the dropdown button itself.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether the dropdown fills the available width.
  final bool isExpanded;

  /// Whether to reduce the height of the dropdown button.
  final bool isDense;

  /// Optional custom dropdown arrow icon.
  final Widget? icon;

  /// Optional arrow color while enabled.
  final Color? iconEnabledColor;

  /// Optional arrow color while disabled.
  final Color? iconDisabledColor;

  /// Arrow icon size.
  final double iconSize;

  /// Optional background color of the open menu.
  final Color? dropdownColor;

  /// Optional corner radius of the open menu.
  final BorderRadius? buttonBorderRadius;

  /// Elevation of the open menu.
  final int elevation;

  /// Optional maximum height of the open menu.
  final double? menuMaxHeight;

  /// Height of each menu item.
  final double? itemHeight;

  /// Optional widget drawn below the button. Pass `SizedBox.shrink()` to
  /// hide the default underline.
  final Widget? underline;

  /// Optional focus highlight color.
  final Color? focusColor;

  /// Optional haptic/acoustic feedback behavior.
  final bool? enableFeedback;

  /// Optional focus node for the dropdown button.
  ///
  /// The caller owns the node and is responsible for disposing it.
  final FocusNode? focusNode;

  /// Whether the dropdown should request focus when first shown.
  final bool autofocus;

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ValueListenableBuilder<SingleSelectState<T>>(
      valueListenable: state,
      builder: (context, current, _) {
        final baseStyle = DefaultTextStyle.of(context).style
            .merge(configs.textStyle);
        final title = buildTitle(context, current, configs, controller);
        final builder = itemBuilder;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?title,
            Padding(
              padding: contentPadding ?? EdgeInsets.zero,
              child: DropdownButton<T>(
                value: current.value,
                hint: hintText == null
                    ? null
                    : Text(
                        hintText!,
                        style: baseStyle
                            .merge(TextStyle(color: configs.disabledColor))
                            .merge(hintStyle),
                      ),
                isExpanded: isExpanded,
                isDense: isDense,
                icon: icon,
                iconEnabledColor: iconEnabledColor,
                iconDisabledColor: iconDisabledColor,
                iconSize: iconSize,
                dropdownColor: dropdownColor,
                borderRadius: buttonBorderRadius,
                elevation: elevation,
                menuMaxHeight: menuMaxHeight,
                itemHeight: itemHeight,
                underline: underline,
                focusColor: focusColor,
                enableFeedback: enableFeedback,
                focusNode: focusNode,
                autofocus: autofocus,
                style: baseStyle,
                onChanged: (value) => handleUserSelection(value, controller),
                items: [
                  for (final option in options)
                    DropdownMenuItem<T>(
                      value: option,
                      enabled: !current.disabledOptions.contains(option),
                      child: builder != null
                          ? builder(
                              option,
                              option == current.value,
                              configs,
                              controller,
                            )
                          : Text(
                              labelFor(option),
                              overflow: TextOverflow.ellipsis,
                              style: optionTextStyle(
                                configs,
                                base: baseStyle,
                                selected: option == current.value,
                                enabled: !current.disabledOptions.contains(
                                  option,
                                ),
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
