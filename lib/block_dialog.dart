/// Block-based, animated dialogs for Flutter with composable layout, typed
/// results, validation and fine-grained dismissal control.
library;

// Main entry for the dialog and the content
export 'src/block_dialog.dart' show BlockDialog;
export 'src/core/block_dialog_content.dart'
    show BlockDialogContent, BlockErrorBuilder;
export 'src/core/block_dialog_host.dart' show BlockDialogPresentation;

// Core
export 'src/core/block_dialog_controller.dart'
    show BlockDialogController, BlockErrorCallback, BlockResultCallback;

// Layout
export 'src/layout/block_row.dart' show BlockRow;
export 'src/layout/blocks/block.dart' show Block, BlockPosition;
export 'src/layout/blocks/block_button.dart'
    show BlockButton, BlockPressedCallback, BlockPressedVoidCallback;
export 'src/layout/blocks/block_checkbox.dart' show BlockCheckbox;
export 'src/layout/blocks/block_chips.dart' show BlockChips;
export 'src/layout/blocks/block_custom.dart'
    show BlockCustom, BlockCustomController;
export 'src/layout/blocks/block_dropdown.dart' show BlockDropdown;
export 'src/layout/blocks/block_media.dart'
    show BlockIcon, BlockImage, BlockProgress;
export 'src/layout/blocks/block_pickers.dart'
    show BlockDatePicker, BlockTimePicker, PickerBlock;
export 'src/layout/blocks/block_radio_group.dart' show BlockRadioGroup;
export 'src/layout/blocks/block_slider.dart' show BlockSlider;
export 'src/layout/blocks/block_spacer.dart' show BlockSpacer;
export 'src/layout/blocks/block_switch.dart' show BlockSwitch;
export 'src/layout/blocks/block_text.dart' show BlockText;
export 'src/layout/blocks/block_text_field.dart'
    show BlockTextField, BlockTextCallback;
export 'src/layout/blocks/single_select_block.dart'
    show
        SingleSelectBlock,
        BlockOptionBuilder,
        BlockTitleBuilder,
        BlockValueChanged;

// Models
export 'src/models/block_override.dart' show BlockOverride;
export 'src/models/blocks_result.dart'
    show BlocksResult, BlockTag, DismissReason;

// Theme
export 'src/theme/dialog_config.dart' show DialogConfig, BlockDialogTheme;

// Animations
export 'src/animations/block_animation/block_animation.dart'
    show BlockAnimation;
export 'src/animations/block_animation/cinematic_block_animation.dart'
    show CinematicBlockAnimation;
export 'src/animations/block_animation/depth_parallax_block_animation.dart'
    show DepthParallaxBlockAnimation;
export 'src/animations/block_animation/elastic_block_animation.dart'
    show ElasticSlideBlockAnimation;
export 'src/animations/block_animation/expand_corner_block_animation.dart'
    show ExpandCornerBlockAnimation;
export 'src/animations/block_animation/scale_block_animation.dart'
    show ScaleBlockAnimation;
export 'src/animations/block_animation/slide_block_animation.dart'
    show SlideBlockAnimation;
