import 'package:block_dialog/src/animations/block_animation/block_animation.dart';
import 'package:block_dialog/src/animations/block_animation/scale_block_animation.dart';
import 'package:material_ui/material_ui.dart';

/// Visual styling, sizing and animation configuration for a block dialog.
///
/// Pass one to `BlockDialog.show(config: ...)`, or set it app-wide with a
/// [BlockDialogTheme] extension on your [ThemeData]. When neither is given,
/// the light defaults below are used in light mode and
/// [DialogConfig.fromColorScheme] is used in dark mode.
@immutable
class DialogConfig {
  /// Default block background color.
  final Color backgroundColor;

  /// Background color when a block is pressed. Also used, blended with
  /// [backgroundColor], for hovered and focused buttons.
  final Color backgroundColorPressed;

  /// Stroke/border color for blocks.
  final Color strokeColor;

  /// Stroke/border width for blocks.
  final double strokeWidth;

  /// Corner radius for the outer corners of the dialog.
  final double borderRadius;

  /// Space between blocks in rows/columns.
  final double blocksSpacing;

  /// Animation applied to blocks on show/hide.
  final BlockAnimation blockAnimation;

  /// Duration of block show animations. Hide animations take 70% of it.
  final Duration animationDuration;

  /// Dimmed background color behind the dialog.
  final Color barrierColor;

  /// Text direction for block content (LTR or RTL).
  final TextDirection? textDirection;

  /// Default padding for blocks without individual padding.
  /// Doesn't affect [BlockButton], so the pressed color fills the block.
  final EdgeInsetsGeometry childrenPadding;

  /// Optional fixed width for the dialog content.
  ///
  /// Defaults to 80% of the screen width, capped at [maxWidth].
  final double? width;

  /// Largest default width of the dialog. Ignored when [width] is set.
  final double maxWidth;

  /// Optional maximum height for the dialog content.
  /// Default is 80% of the available screen height.
  final double? maxHeight;

  /// Optional default text style for all texts in all supported block types.
  final TextStyle? textStyle;

  /// Default minimum height for blocks. Default is 50.
  ///
  /// A [BlockText] that is not a dialog title and is alone in its row gets
  /// twice this height, unless its `expand` is false.
  final double defaultMinBlockHeight;

  /// Color for disabled text and controls.
  final Color disabledColor;

  /// Foreground color of the error banner.
  final Color errorColor;

  /// Background color of the error banner.
  final Color errorBackgroundColor;

  /// Text color of a destructive [BlockButton].
  final Color destructiveColor;

  /// Extra style for the label of a positive [BlockButton].
  /// Defaults to bold text.
  final TextStyle? positiveTextStyle;

  /// Delay, as a fraction of [animationDuration], between the entrance of
  /// one row and the next.
  final double staggerStep;

  /// Largest delay, as a fraction of [animationDuration], for any row.
  final double maxStagger;

  /// Create a new configuration set for the dialog.
  const DialogConfig({
    this.backgroundColor = const Color(0xFFF8FAFC),
    this.backgroundColorPressed = const Color(0xFFE2E8F0),
    this.strokeColor = const Color(0xFFCBD5E1),
    this.strokeWidth = 1.0,
    this.borderRadius = 20.0,
    this.blocksSpacing = 2.0,
    this.width,
    this.maxWidth = 560.0,
    this.textStyle,
    this.maxHeight,
    this.textDirection,
    this.defaultMinBlockHeight = 50.0,
    this.childrenPadding = const EdgeInsets.all(5),
    this.animationDuration = const Duration(milliseconds: 700),
    this.blockAnimation = const ScaleBlockAnimation(),
    this.barrierColor = const Color(0xB3000000),
    this.disabledColor = const Color(0xFF9E9E9E),
    this.errorColor = const Color(0xFFD32F2F),
    this.errorBackgroundColor = const Color(0xFFFFCDD2),
    this.destructiveColor = const Color(0xFFD32F2F),
    this.positiveTextStyle,
    this.staggerStep = 0.06,
    this.maxStagger = 0.4,
  }) : assert(staggerStep >= 0),
       assert(maxStagger >= 0 && maxStagger < 1);

  /// A configuration whose colors come from [colorScheme], so the dialog
  /// matches the app in both light and dark mode.
  factory DialogConfig.fromColorScheme(
    ColorScheme colorScheme, {
    TextStyle? textStyle,
  }) {
    return DialogConfig(
      backgroundColor: colorScheme.surfaceContainerHigh,
      backgroundColorPressed: colorScheme.surfaceContainerHighest,
      strokeColor: colorScheme.outlineVariant,
      disabledColor: colorScheme.onSurface.withValues(alpha: 0.38),
      errorColor: colorScheme.onErrorContainer,
      errorBackgroundColor: colorScheme.errorContainer,
      destructiveColor: colorScheme.error,
      positiveTextStyle: TextStyle(
        color: colorScheme.primary,
        fontWeight: FontWeight.bold,
      ),
      textStyle: TextStyle(color: colorScheme.onSurface).merge(textStyle),
    );
  }

  /// [DialogConfig.fromColorScheme] using the color scheme of [theme].
  factory DialogConfig.fromTheme(ThemeData theme) =>
      DialogConfig.fromColorScheme(theme.colorScheme);

  /// The configuration to use in [context] when [config] may be null.
  ///
  /// Order: [config], then a [BlockDialogTheme] on the ambient [Theme],
  /// then the light defaults (light mode) or
  /// [DialogConfig.fromColorScheme] (dark mode).
  static DialogConfig resolve(BuildContext context, [DialogConfig? config]) {
    if (config != null) return config;
    final theme = Theme.of(context);
    final fromExtension = theme.extension<BlockDialogTheme>()?.config;
    if (fromExtension != null) return fromExtension;
    if (theme.brightness == Brightness.dark) {
      return DialogConfig.fromTheme(theme);
    }
    return const DialogConfig();
  }

  /// The width of the dialog content for a screen [screenWidth] wide.
  double resolveWidth(double screenWidth) {
    final explicit = width;
    if (explicit != null) return explicit;
    final preferred = screenWidth * 0.8;
    return preferred < maxWidth ? preferred : maxWidth;
  }

  /// Copy this configuration, replacing the given values.
  ///
  /// Use the `clear…` flags to reset a nullable value back to null.
  DialogConfig copyWith({
    Color? backgroundColor,
    Color? backgroundColorPressed,
    Color? strokeColor,
    double? strokeWidth,
    double? borderRadius,
    double? blocksSpacing,
    BlockAnimation? blockAnimation,
    Duration? animationDuration,
    Color? barrierColor,
    TextDirection? textDirection,
    bool clearTextDirection = false,
    EdgeInsetsGeometry? childrenPadding,
    double? width,
    bool clearWidth = false,
    double? maxWidth,
    double? maxHeight,
    bool clearMaxHeight = false,
    TextStyle? textStyle,
    bool clearTextStyle = false,
    double? defaultMinBlockHeight,
    Color? disabledColor,
    Color? errorColor,
    Color? errorBackgroundColor,
    Color? destructiveColor,
    TextStyle? positiveTextStyle,
    bool clearPositiveTextStyle = false,
    double? staggerStep,
    double? maxStagger,
  }) {
    return DialogConfig(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundColorPressed:
          backgroundColorPressed ?? this.backgroundColorPressed,
      strokeColor: strokeColor ?? this.strokeColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      blocksSpacing: blocksSpacing ?? this.blocksSpacing,
      blockAnimation: blockAnimation ?? this.blockAnimation,
      animationDuration: animationDuration ?? this.animationDuration,
      barrierColor: barrierColor ?? this.barrierColor,
      textDirection: clearTextDirection
          ? null
          : (textDirection ?? this.textDirection),
      childrenPadding: childrenPadding ?? this.childrenPadding,
      width: clearWidth ? null : (width ?? this.width),
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: clearMaxHeight ? null : (maxHeight ?? this.maxHeight),
      textStyle: clearTextStyle ? null : (textStyle ?? this.textStyle),
      defaultMinBlockHeight:
          defaultMinBlockHeight ?? this.defaultMinBlockHeight,
      disabledColor: disabledColor ?? this.disabledColor,
      errorColor: errorColor ?? this.errorColor,
      errorBackgroundColor: errorBackgroundColor ?? this.errorBackgroundColor,
      destructiveColor: destructiveColor ?? this.destructiveColor,
      positiveTextStyle: clearPositiveTextStyle
          ? null
          : (positiveTextStyle ?? this.positiveTextStyle),
      staggerStep: staggerStep ?? this.staggerStep,
      maxStagger: maxStagger ?? this.maxStagger,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DialogConfig &&
        other.backgroundColor == backgroundColor &&
        other.backgroundColorPressed == backgroundColorPressed &&
        other.strokeColor == strokeColor &&
        other.strokeWidth == strokeWidth &&
        other.borderRadius == borderRadius &&
        other.blocksSpacing == blocksSpacing &&
        other.blockAnimation == blockAnimation &&
        other.animationDuration == animationDuration &&
        other.barrierColor == barrierColor &&
        other.textDirection == textDirection &&
        other.childrenPadding == childrenPadding &&
        other.width == width &&
        other.maxWidth == maxWidth &&
        other.maxHeight == maxHeight &&
        other.textStyle == textStyle &&
        other.defaultMinBlockHeight == defaultMinBlockHeight &&
        other.disabledColor == disabledColor &&
        other.errorColor == errorColor &&
        other.errorBackgroundColor == errorBackgroundColor &&
        other.destructiveColor == destructiveColor &&
        other.positiveTextStyle == positiveTextStyle &&
        other.staggerStep == staggerStep &&
        other.maxStagger == maxStagger;
  }

  @override
  int get hashCode => Object.hashAll([
    backgroundColor,
    backgroundColorPressed,
    strokeColor,
    strokeWidth,
    borderRadius,
    blocksSpacing,
    blockAnimation,
    animationDuration,
    barrierColor,
    textDirection,
    childrenPadding,
    width,
    maxWidth,
    maxHeight,
    textStyle,
    defaultMinBlockHeight,
    disabledColor,
    errorColor,
    errorBackgroundColor,
    destructiveColor,
    positiveTextStyle,
    staggerStep,
    maxStagger,
  ]);
}

/// App-wide [DialogConfig], set through [ThemeData.extensions].
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [BlockDialogTheme(DialogConfig(borderRadius: 12))],
///   ),
/// );
/// ```
class BlockDialogTheme extends ThemeExtension<BlockDialogTheme> {
  /// Create a theme extension holding [config].
  const BlockDialogTheme(this.config);

  /// The configuration used by dialogs that are not given one.
  final DialogConfig config;

  /// The [BlockDialogTheme] of the closest [Theme], if any.
  static BlockDialogTheme? of(BuildContext context) =>
      Theme.of(context).extension<BlockDialogTheme>();

  @override
  BlockDialogTheme copyWith({DialogConfig? config}) =>
      BlockDialogTheme(config ?? this.config);

  @override
  BlockDialogTheme lerp(BlockDialogTheme? other, double t) {
    if (other == null) return this;
    final a = config;
    final b = other.config;
    return BlockDialogTheme(
      (t < 0.5 ? a : b).copyWith(
        backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
        backgroundColorPressed: Color.lerp(
          a.backgroundColorPressed,
          b.backgroundColorPressed,
          t,
        ),
        strokeColor: Color.lerp(a.strokeColor, b.strokeColor, t),
        barrierColor: Color.lerp(a.barrierColor, b.barrierColor, t),
        disabledColor: Color.lerp(a.disabledColor, b.disabledColor, t),
        errorColor: Color.lerp(a.errorColor, b.errorColor, t),
        errorBackgroundColor: Color.lerp(
          a.errorBackgroundColor,
          b.errorBackgroundColor,
          t,
        ),
        destructiveColor: Color.lerp(a.destructiveColor, b.destructiveColor, t),
      ),
    );
  }
}
