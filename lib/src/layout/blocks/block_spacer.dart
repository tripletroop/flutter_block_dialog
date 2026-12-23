import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Spacer block for vertical gaps inside dialogs.
class BlockSpacer extends Block {
  /// Create a gap [height] pixels tall.
  BlockSpacer({
    super.flex = 1,
    super.override,
    required double height,
    super.blockTag,
    super.visible,
  }) : super(minHeight: height);

  @override
  bool get usesDialogDecoration => false;

  /// Builds an empty box with the configured height.
  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    return SizedBox(height: minHeight);
  }
}
