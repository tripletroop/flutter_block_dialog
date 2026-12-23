import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Error banner shown beneath the dialog when a button reports an error or
/// validation fails. Announced to screen readers when it appears.
class DialogError extends StatelessWidget {
  /// Create an error banner.
  const DialogError({
    super.key,
    required this.errorMessage,
    required this.onClear,
    this.width,
    this.configs = const DialogConfig(),
  });

  /// The message to show.
  final String errorMessage;

  /// Callback to clear the error.
  final VoidCallback? onClear;

  /// Optional width of the banner. Defaults to the dialog width.
  final double? width;

  /// Colors and radius of the banner.
  final DialogConfig configs;

  @override
  Widget build(BuildContext context) {
    final closeLabel =
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        )?.closeButtonTooltip ??
        'Close';
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: width ?? configs.resolveWidth(MediaQuery.sizeOf(context).width),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: configs.errorBackgroundColor,
          borderRadius: BorderRadius.circular(configs.borderRadius),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: configs.errorColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                errorMessage,
                style: (configs.textStyle ?? const TextStyle()).merge(
                  TextStyle(
                    color: configs.errorColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: closeLabel,
              icon: Icon(Icons.close, size: 18, color: configs.errorColor),
              onPressed: onClear,
            ),
          ],
        ),
      ),
    );
  }
}
