import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Abstract base class for custom block controllers.
/// Extend this class to create a controller for your BlockCustom widget.
abstract class BlockCustomController extends ChangeNotifier {
  bool _attached = false;

  /// Build the result value for this custom block.
  /// This is called when the dialog collects results. Return null to
  /// contribute nothing.
  dynamic buildResult();

  /// Check the value of this custom block. Return an error message, or null
  /// when it is valid. Called by [BlockDialogController.validate].
  String? validate() => null;

  /// The controller of the dialog this block lives in. Available once the
  /// block has been built.
  late final BlockDialogController dialogController;

  /// The context of the block, once it has been built.
  late final BuildContext context;

  void _attachedDialogController(
    BuildContext context,
    BlockDialogController dialogController,
  ) {
    if (_attached) return;
    this.dialogController = dialogController;
    this.context = context;
    _attached = true;
  }
}

/// Custom block for embedding any widget, optionally with its own
/// [BlockCustomController].
class BlockCustom<T extends BlockCustomController> extends Block {
  /// Custom block for embedding any widget with a custom controller.
  /// The blockController must extend [BlockCustomController] and implement [buildResult].
  /// This allows you to:
  /// - Manage custom state in your controller
  /// - React to state changes with ValueListenableBuilder
  /// - Access other blocks via the dialog controller
  BlockCustom({
    this.blockController,
    required this.builder,
    super.flex = 1,
    super.override,
    super.minHeight,
    super.blockTag,
    super.visible,
    this.matchDialogTheme = true,
    this.disposeController = true,
  });

  /// The custom controller instance for this block.
  /// Must extend [BlockCustomController] and implement [buildResult].
  final T? blockController;

  /// Builder function that creates the widget for this block.
  /// Receives the controller and dialog config for customization.
  final Widget Function(
    BuildContext context,
    BlockDialogController dialogController,
    T? blockController,
    DialogConfig configs,
  )
  builder;

  /// Whether to apply dialog background/stroke decoration to this block.
  final bool matchDialogTheme;

  /// Whether to dispose [blockController] when the dialog closes.
  /// Set to false if you keep using the controller afterwards.
  final bool disposeController;

  @override
  bool get usesDialogDecoration => matchDialogTheme;

  /// Returns the result value by calling the blockController's buildResult method.
  @override
  dynamic readValue() {
    return blockController?.buildResult();
  }

  @override
  String? validate() => blockController?.validate();

  @override
  void dispose() {
    if (disposeController) blockController?.dispose();
    super.dispose();
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController dialogController,
    DialogConfig configs,
  ) {
    if (blockController == null) {
      return builder(context, dialogController, blockController, configs);
    } else {
      blockController!._attachedDialogController(context, dialogController);
      return ListenableBuilder(
        listenable: blockController!,
        builder: (context, child) =>
            builder(context, dialogController, blockController, configs),
      );
    }
  }
}
