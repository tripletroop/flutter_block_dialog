## 7.0.1

- Updated the package description and pub.dev topics.

## 7.0.0

### Added

- Presets: `BlockDialog.alert`, `confirm` and `prompt`.
- `BlockDialog.showSheet` to show the dialog at the bottom of the screen.
- Validation: `validator` on text fields, `isRequired` on selection blocks,
  `controller.validate()` and `BlockButton(validateBlocks: true)`.
- New blocks: `BlockSwitch`, `BlockSlider`, `BlockChips`, `BlockDatePicker`,
  `BlockTimePicker`, `BlockIcon`, `BlockImage`, `BlockProgress`.
- Show and hide blocks with `controller.setBlockVisible`.
- Multi-step flows with `controller.replaceRows`.
- `controller.close()`, `controller.block<T>(tag)` and typed `BlockTag`s.
- Dark mode support and an app-wide `BlockDialogTheme`.
- Accessibility: keyboard support (Enter, Escape) and screen reader labels.

### Fixed

- `BlockDialog.show<T>` crashed when a button closed the dialog.
- Text field errors and tristate checkboxes could not be cleared.
- `DialogConfig.borderRadius` was ignored.
- A button whose callback threw stayed stuck on its loading spinner.
- `BlockDialog.buildContent` did not work on its own.
- Tapping between blocks closed the dialog.
- Memory leaks: blocks and animations were never disposed.

### Breaking changes

- Blocks are disposed when their dialog closes: build new rows for every
  dialog.
- `BlockRow` and `BlockOverride` are immutable.
- `BlocksResult.getValue` throws a `StateError` when the value is missing.
  Use `tryGetValue` when it may be absent.
- `setBlockCheckboxEnabled` takes a `bool`.
- Requires Flutter 3.47 or newer.
- `configs:` is renamed to `config:`, and `dontExpand:` to `expand:`. The old
  names still work but are deprecated.

## 6.0.0

### Added

- BlockDropdown: a dropdown block with the same API as BlockRadioGroup
  (initial value, disabled options, title, runtime setters).
- Optional title above BlockRadioGroup and BlockDropdown, with a
  `titleBuilder` for custom title widgets. The builder is also called when
  the title is null, so it must handle null.
- Runtime title updates: `setTitle()` on both blocks, plus
  `BlockDialogController.setBlockRadioGroupTitle()` and
  `setBlockDropdownTitle()`.
- `BlockDialogController.setBlockDropdownValue()` and
  `setBlockDropdownOptionEnabled()`.
- Staggered animation: rows now enter top to bottom and leave bottom to top.
- Reduced-motion support: when the system has animations disabled, blocks
  fade in and out instead of moving.

### Changed

- **Breaking:** BlockRadioGroup `focusNode` replaced by `focusNodeBuilder`.
  The builder must return the same node for the same option each time, and
  the caller disposes the nodes.
- **Breaking:** BlockRadioGroup `titleAlignment` renamed to
  `tileTitleAlignment`.
- BlockRadioGroup `autofocus` now focuses a single option (the initial
  value, or the first option) instead of every tile.
- Smoother animations: slide, scale and elastic now use eased curves
  instead of linear ones, and blocks fade in before they finish moving.
- Cinematic animation now tilts in 3D, so `perspective` and `rotation` have a
  visible effect.
- Exit animations are faster than entrance animations.

### Fixed

- Selection can now be cleared with `setSelectedValue(null)` and
  `setBlockRadioGroupValue(tag, null)`.
- Fix a focus assertion when a single `focusNode` was shared by several
  radio tiles.

## 5.0.0

### Breaking changes

- Migrated to material_ui, replacing the legacy Material UI compatibility layer.

## 4.0.0

### Added

- Block Rebuilding: Added rebuildBlock(String blockTag) to BlockDialogController, allowing individual blocks to be rebuilt programmatically using their unique tags.

- Controller Access in Radio Group: Extended BlockRadioGroup.itemBuilder to provide access to BlockDialogController, enabling dynamic generation of radio group items based on the results of other blocks.

### Changed

- Updated the Block superclass to support programmatic rebuilding of individual blocks.

### Breaking changes

- BlockRadioGroup.itemBuilder now accepts four parameters instead of three. Existing implementations must be updated to include the BlockDialogController parameter.

## 3.1.0

### Added

- Added `freeze` support to `BlockRow` as a tri-state flag (`true` / `false` / `null`) to control whether a row is outside the scrollable area.
- Added default freeze behavior when `freeze` is not set:
  - first row is frozen if it contains a single `BlockText` with `isDialogTitle: true`
  - last row is frozen if it contains only `BlockButton` blocks
- Added `BlockRow.copyWith(...)`.

### Changed

- `BlockDialogContent` now supports mixed layout sections:
  - frozen rows at the top
  - a scrollable middle section
  - frozen rows at the bottom
- Frozen-row placement is now validated and throws a `FlutterError` when frozen rows are placed in the middle.

### Fixed

- Fixed `matchBlocksHeight` wiring by stretching row children when enabled, so shorter blocks correctly match the tallest block in the row.
- Added/updated widget tests for frozen rows and `matchBlocksHeight` behavior.

## 3.0.1

- Added pub.dev topics to improve package discoverability.

## 3.0.0

### Breaking changes

- Renamed `InputField` to `TextField` to better match Flutter's naming conventions.

### Added

- Added a function to `BlockDialogController` that allows other blocks to trigger a `BlockButton`'s `onTap` callback.
- Added an optional `errorBuilder` parameter to `showDialog()`, allowing complete customization of the dialog error UI.

### Migration

Replace all usages of:

```dart
InputField(...)
```

with:

```dart
TextField(...)
```

No other API changes are required.

## 2.0.2

- `BlockButton` can now accept loadingWidget in case the user want to provide his own loading widget
- Merged `Block`'s attributes `resultID` and `blockTag` into single value which is `blockTag`

## 2.0.0

### Breaking changes

- Added configurable dialog width through `DialogConfig`.
- Individual dialog rows can now override the dialog width.
- Added a global `TextStyle` to `DialogConfig` that is used by all standard text blocks by default.
- Removed `BlockShaker`.
- Dialog shaking is now handled by `BlockDialogController`.
- `BlockCustom` now owns its own controller.
- `BlockButton` removed onValidate and added onPressedWithError

### Added

- Added `isPositive` to `BlockButton` for highlighting primary actions.
- Added `isDialogTitle` to `BlockText` for highlighting dialog titles.
- Added interactive APIs to `BlockDialogController` allowing blocks to communicate with and control other blocks.
- Added `BlockCustomController`, enabling custom blocks to:
  - rebuild themselves,
  - produce block results,
  - interact with other dialog blocks.

### Changed

- Dialog layout is now significantly more customizable.
- Styling can now be controlled globally while still allowing individual blocks to override styles.
- Internal controller architecture has been redesigned for greater flexibility and interaction between blocks.

## 1.2.0

### Added

- Added `getBlockByTag` to `BlockDialogController` to allow accessing blocks from anywhere using the controller.
- `BlockButton.onValidate` and `BlockButton.onPressed` now return the dialog controller instance for easier access to other blocks during interactions.

### Fixed

- Fixed `RenderFlex` overflow issues when the software keyboard pushes the dialog layout.
- Fixed `DialogConfig` children padding affecting `DialogButton` background coloring on press states.

## 1.1.1

### Fixed

- Added missing `padding` parameter to `BlockOverride` constructor

### Changed

- Updated `BlockButton.onPressed` to use `FutureOr<void>` instead of `Function`
- Updated `BlockValidation` to use `FutureOr<String?>`
- Improved documentation to clarify async behavior and loading handling

## 1.1.0

### Added

- Support for `initialValue` in `BlockInputField`
- New configuration options in `DialogConfig`:
  - `maxWidth`
  - `maxHeight`
  - `childrenPadding`
  - `textDirection`
- Ability for individual blocks to override default padding
- Ability to trigger shake animation on specific blocks from `onValidate` callback (useful for validation feedback)

### Changed

- Enhanced layout flexibility and responsiveness through new sizing and padding controls

## 1.0.1

- Fixed BlockCustom decoration logic when `matchDialogTheme` is enabled/disabled.

## 1.0.0

- Initial release of block-based dialog system.
- Composable rows and blocks with automatic position resolving.
- Built-in blocks: text, input, checkbox, radio group, button, spacer, custom.
- Typed results with `BlocksResult` and per-block `resultId` keys.
- Animated dimmed barrier synchronized with dialog animation.
- Multiple block animations (slide, scale, elastic, depth, cinematic, expand-from-corner).
- Customizable styling via `DialogConfig`.
