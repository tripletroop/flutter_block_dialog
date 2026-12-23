import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Text block for titles, body copy, or messages.
class BlockText extends Block {
  /// Create a text block showing [text].
  BlockText(
    String text, {
    super.flex = 1,
    super.override,
    this.strutStyle,
    this.style,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.isDialogTitle = false,
    bool? expand,
    @Deprecated('Use expand: false instead. Will be removed in 8.0.0.')
    bool dontExpand = false,
    super.minHeight,
    super.blockTag,
    super.visible,
    this.textAlign = TextAlign.center,
  }) : expand = expand ?? !dontExpand,
       _text = ValueNotifier<String>(text);

  /// Whether this text block is the dialog title. A title is bold, is
  /// announced as a heading, names the dialog route for screen readers and,
  /// as the only block of the first row, stays outside the scrolling area.
  final bool isDialogTitle;

  /// Whether a text block that is not a title and is alone in its row gets
  /// twice [DialogConfig.defaultMinBlockHeight]. Defaults to true.
  final bool expand;

  /// The inverse of [expand].
  @Deprecated('Use expand instead. Will be removed in 8.0.0.')
  bool get dontExpand => !expand;

  /// Optional text style.
  final TextStyle? style;

  /// Optional strut style.
  final StrutStyle? strutStyle;

  /// Text alignment inside the block.
  final TextAlign textAlign;

  /// Optional text direction.
  final TextDirection? textDirection;

  /// Optional locale used for text shaping.
  final Locale? locale;

  /// Optional soft wrap behavior.
  final bool? softWrap;

  /// Optional overflow behavior.
  final TextOverflow? overflow;

  /// Optional text scaling configuration.
  final TextScaler? textScaler;

  /// Optional maximum number of lines.
  final int? maxLines;

  /// Optional semantic label.
  final String? semanticsLabel;

  /// Optional text width basis.
  final TextWidthBasis? textWidthBasis;

  /// Optional text height behavior.
  final TextHeightBehavior? textHeightBehavior;

  /// Optional text selection color.
  final Color? selectionColor;

  final ValueNotifier<String> _text;

  /// Current text value displayed by this block.
  String get text => _text.value;

  /// Update the displayed text.
  void setText(String value) {
    _text.value = value;
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return Center(
      child: ValueListenableBuilder<String>(
        valueListenable: _text,
        builder: (context, text, _) => Semantics(
          header: isDialogTitle,
          child: Text(
            text,
            strutStyle: strutStyle,
            textAlign: textAlign,
            textDirection: textDirection,
            locale: locale,
            softWrap: softWrap,
            overflow: overflow,
            textScaler: textScaler,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
            textWidthBasis: textWidthBasis,
            textHeightBehavior: textHeightBehavior,
            selectionColor: selectionColor,
            style: (configs.textStyle ?? const TextStyle()).merge(
              isDialogTitle
                  ? const TextStyle(fontWeight: FontWeight.bold).merge(style)
                  : style,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}
