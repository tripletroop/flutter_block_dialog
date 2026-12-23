import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// A centered icon, for example as a hero header above the title.
class BlockIcon extends Block {
  /// Create an icon block.
  BlockIcon(
    this.icon, {
    this.size = 48,
    this.color,
    this.semanticLabel,
    this.matchDialogTheme = true,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  });

  /// The icon to show.
  final IconData icon;

  /// Icon size.
  final double size;

  /// Icon color. Defaults to the text color.
  final Color? color;

  /// Label announced by screen readers. Without it the icon is decorative.
  final String? semanticLabel;

  /// Whether to draw the dialog background and stroke behind the icon.
  final bool matchDialogTheme;

  @override
  bool get usesDialogDecoration => matchDialogTheme;

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return Center(
      child: Icon(
        icon,
        size: size,
        color: color ?? configs.textStyle?.color,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

/// An image that fills the block, clipped to the block corners.
class BlockImage extends Block {
  /// Create an image block.
  BlockImage(
    this.image, {
    this.height = 160,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  });

  /// The image, e.g. `AssetImage('assets/hero.png')` or `NetworkImage(url)`.
  final ImageProvider image;

  /// Image height.
  final double height;

  /// How the image fills the block.
  final BoxFit fit;

  /// Label announced by screen readers. Without it the image is decorative.
  final String? semanticLabel;

  @override
  bool get usesContentPadding => false;

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return ClipRRect(
      borderRadius: borderRadiusFor(configs),
      child: Image(
        image: image,
        height: height,
        width: double.infinity,
        fit: fit,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      ),
    );
  }
}

/// A progress bar with an optional label. Use `value: null` for an
/// indeterminate bar, and [setProgress] to update it.
class BlockProgress extends Block {
  /// Create a progress block.
  BlockProgress({
    double? value,
    String? label,
    this.color,
    this.textStyle,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : _state = ValueNotifier((value: value, label: label));

  /// Color of the bar.
  final Color? color;

  /// Extra style for the label.
  final TextStyle? textStyle;

  final ValueNotifier<({double? value, String? label})> _state;

  /// Current progress (0..1), or null when indeterminate.
  double? get progress => _state.value.value;

  /// Current label.
  String? get label => _state.value.label;

  /// Update the progress (0..1, or null for indeterminate).
  void setProgress(double? value) {
    _state.value = (value: value?.clamp(0.0, 1.0), label: label);
  }

  /// Update the label. Pass null to remove it.
  void setLabel(String? label) {
    _state.value = (value: progress, label: label);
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
      builder: (context, state, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  state.label!,
                  textAlign: TextAlign.center,
                  style: (configs.textStyle ?? const TextStyle()).merge(
                    textStyle,
                  ),
                ),
              ),
            LinearProgressIndicator(
              value: state.value,
              color: color,
              semanticsLabel: state.label,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}
