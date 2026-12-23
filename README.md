# block_dialog

Block-based, animated dialogs for Flutter: build a dialog from rows of blocks, read every value back as a typed result, validate input, and run multi-step flows — with full interaction among blocks and fine-grained dismissal control.

![Block Dialog preview](https://raw.githubusercontent.com/tripletroop/flutter_block_dialog/main/assets/images/demo.gif)

## Features

- Compose dialogs from rows of blocks: text, text fields, checkboxes, switches, radio groups, dropdowns, chips, sliders, date and time pickers, icons, images, progress bars, spacers, buttons, and your own custom blocks.
- One-line presets: `BlockDialog.alert`, `BlockDialog.confirm`, `BlockDialog.prompt`.
- Typed results with `BlocksResult<T>` and typed `BlockTag`s.
- Built-in validation: validators, required fields, shaking invalid blocks and an error banner.
- Blocks talk to each other through the `BlockDialogController`: change text, enable buttons, show or hide blocks, replace all rows for a wizard.
- Six entrance/exit animations, staggered row by row, with reduced-motion support.
- Light and dark mode from your app theme, or one config for the whole app.
- Accessible: buttons are announced and keyboard-focusable, Enter triggers the primary action, Escape cancels.
- Shown as a centered dialog, as a bottom sheet, or embedded anywhere.

## Install

```yaml
dependencies:
  block_dialog: ^7.0.1
```

Requires Flutter 3.47 or newer.

## Quick start

```dart
final result = await BlockDialog.show<String>(
  context,
  rows: [
    BlockRow(blocks: [BlockText('Create account', isDialogTitle: true)]),
    BlockRow(blocks: [
      BlockTextField(
        blockTag: 'email',
        hintText: 'Email',
        validator: (v) => v.contains('@') ? null : 'Enter a valid email',
      ),
    ]),
    BlockRow(blocks: [
      BlockTextField(blockTag: 'password', hintText: 'Password', obscureText: true),
    ]),
    BlockRow(blocks: [
      BlockButton(label: 'Cancel'),
      BlockButton(
        label: 'Continue',
        isPositive: true,
        payload: 'continue',
        validateBlocks: true, // runs the validators first
      ),
    ]),
  ],
);

if (result != null && result.dismissedByButton && result.payload == 'continue') {
  final email = result.getValue<String>(blockTag: 'email');
}
```

> **Create new rows for every dialog.** Blocks keep their own state and are disposed when their dialog closes, so a block cannot be shown twice.

## Presets

```dart
await BlockDialog.alert(context, title: 'Saved', message: 'Your changes are saved.');

final delete = await BlockDialog.confirm(
  context,
  title: 'Delete photo?',
  message: 'This cannot be undone.',
  confirmLabel: 'Delete',
  isDestructive: true,
); // true only when "Delete" was pressed

final name = await BlockDialog.prompt(
  context,
  title: 'Rename',
  validator: (v) => v.trim().isEmpty ? 'Name is required' : null,
); // null when canceled
```

## Blocks

| Block | Value in the result |
| --- | --- |
| `BlockText` — text or the dialog title (`isDialogTitle: true`) | — |
| `BlockTextField` — text input, with an optional `validator` | `String` |
| `BlockCheckbox` — checkbox, optionally `tristate` or `isRequired` | `bool?` |
| `BlockSwitch` — on/off switch | `bool` |
| `BlockRadioGroup<T>` — single choice | `T?` |
| `BlockDropdown<T>` — single choice in a menu | `T?` |
| `BlockChips<T>` — multiple choice, with `minSelected` / `maxSelected` | `List<T>` |
| `BlockSlider` — number between `min` and `max` | `double` |
| `BlockDatePicker` / `BlockTimePicker` | `DateTime?` / `TimeOfDay?` |
| `BlockIcon`, `BlockImage` — hero headers | — |
| `BlockProgress` — progress bar, update with `setProgress` | — |
| `BlockButton` — action button (optionally closes the dialog) | — |
| `BlockSpacer` — vertical gap | — |
| `BlockCustom` — any widget, optionally with a `BlockCustomController` | whatever `buildResult()` returns |

A block only appears in `BlocksResult.values` when it has a `blockTag`, is visible and has a value.

## Buttons and async actions

```dart
BlockButton(
  label: 'Save',
  isPositive: true,        // bold, and triggered by the Enter key
  closeOnPress: true,      // the default
  onPressed: (result, controller) async {
    await api.save(result.values); // a spinner shows while this runs
  },
)
```

- If `onPressed` **throws**, the dialog stays open and the error appears in the error banner.
- `onPressedWithError` may **return** an error message instead; the dialog stays open and shows it.
- `closeOnPress: false` keeps the dialog open; close it later with `controller.close(payload)`.
- `isDestructive: true` colors the label with `DialogConfig.destructiveColor`.
- `validateBlocks: true` runs `controller.validate()` before the callback.

## Validation and errors

- `BlockTextField(validator: ...)` shows its message under the field.
- `isRequired: true` on `BlockCheckbox`, `BlockSwitch`, `BlockRadioGroup`, `BlockDropdown`, the pickers; `minSelected` on `BlockChips`.
- `BlockCustomController.validate()` for custom blocks.
- `controller.validate()` checks every visible block, shakes the invalid ones and shows the first error in the banner. It returns `true` when everything is valid.
- `controller.showError(message)` / `controller.hideError()` control the banner yourself.
- Replace the banner with `errorBuilder`:

```dart
BlockDialog.show(
  context,
  errorBuilder: (message, hideError, width) => MyBanner(message, onClose: hideError),
  rows: [...],
);
```

## Blocks interaction through the `BlockDialogController`

Every block callback receives the controller. Reach any block by its tag:

```dart
BlockSwitch(
  label: 'Custom amount',
  onChanged: (on, controller) {
    controller.setBlockVisible('amount', on);
    controller.block<BlockButton>('pay')?.setEnabled(true);
  },
)
```

`controller.block<T>(tag)` gives you every method of a block (`setValue`, `setTitle`, `setEnabled`…). In debug mode, a missing tag or a wrong type is reported in the console. The controller also has shortcuts:

- All blocks: `rebuildBlock`, `shakeBlock`, `setBlockVisible`
- `BlockText`: `setBlockText`
- `BlockButton`: `setBlockButtonLabel`, `setBlockButtonEnabled`, `performButtonTap`
- `BlockCheckbox`: `setBlockCheckboxValue`, `toggleBlockCheckboxValue`, `setBlockCheckboxEnabled`
- `BlockRadioGroup` / `BlockDropdown`: `setBlockRadioGroupValue`, `setBlockRadioGroupOptionEnabled`, `setBlockRadioGroupTitle` (and the `setBlockDropdown…` equivalents)
- `BlockTextField`: `setBlockTextFieldText`, `appendBlockTextFieldText`, `setBlockTextFieldErrorText`, `setBlockTextFieldEnabled`, `setBlockTextFieldReadOnly`, `clearBlockTextField`, `focusBlockTextField`, `unfocusBlockTextField`
- `BlockCustom`: `getBlockCustomController`
- The dialog: `validate`, `showError`, `hideError`, `close`, `replaceRows`, `collectResults`

### Showing and hiding blocks

Pass `visible: false` to start hidden, then call `controller.setBlockVisible(tag, true)`. The dialog resizes with an animation and the corners are recomputed. Hidden blocks are skipped by validation and left out of the result.

## Multi-step flows

`controller.replaceRows` animates the current blocks out and new ones in. Values of earlier steps stay in the final result.

```dart
BlockButton(
  label: 'Next',
  closeOnPress: false,
  validateBlocks: true,
  onPressed: (_, controller) => controller.replaceRows(stepTwoRows()),
)
```

## Results and dismissal

```dart
final result = await BlockDialog.show<int>(context, rows: rows);
```

- `result` is `null` only when the route is removed without a result.
- `result.dismissReason` is `button`, `canceled` (barrier, back button or Escape) or `programmatic` (`controller.close`).
- `result.payload` is the `payload` of the button that closed the dialog, typed `T`. A payload of another type is dropped (and reported in debug mode).
- Read values with `getValue<V>(blockTag:)` (throws when missing), `tryGetValue<V>(tag)` or `getValueOr<V>(tag, fallback)`.
- `barrierDismissible: false` keeps the dialog open on barrier taps and Escape.

### Typed tags

```dart
const emailTag = BlockTag<String>('email');

BlockTextField(blockTag: emailTag.name);
// ...
final String? email = result.read(emailTag);
```

## Styling and themes

```dart
const DialogConfig(
  backgroundColor: Color(0xFFF8FAFC),
  backgroundColorPressed: Color(0xFFE2E8F0),
  strokeColor: Color(0xFFCBD5E1),
  strokeWidth: 1,
  borderRadius: 20,
  blocksSpacing: 6,
  maxWidth: 560,        // default width is 80% of the screen, capped here
  barrierColor: Color(0xB3000000),
  animationDuration: Duration(milliseconds: 420),
  blockAnimation: BlockAnimation.cinematic(),
  textStyle: TextStyle(fontSize: 16, color: Colors.black87),
  positiveTextStyle: TextStyle(fontWeight: FontWeight.bold),
)
```

- Pass it per dialog with `BlockDialog.show(config: ...)`.
- Or set it once for the app:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: [BlockDialogTheme(DialogConfig.fromColorScheme(myColorScheme))],
  ),
);
```

- Without a config, light mode uses the defaults above and dark mode uses `DialogConfig.fromTheme(Theme.of(context))`.

## Animations

- `BlockAnimation.scale` (default)
- `BlockAnimation.slide()`
- `BlockAnimation.elastic`
- `BlockAnimation.depth`
- `BlockAnimation.cinematic()` — includes a blur, which is costly on low-end devices; pass `blurSigma: 0` to turn it off
- `BlockAnimation.expandFromCorner()`

Rows enter one after another (`staggerStep`, `maxStagger`). When the system asks for reduced motion, blocks only fade and shaking is skipped. Extend `BlockAnimation` to write your own.

## Per-block overrides

```dart
BlockTextField(
  override: const BlockOverride(
    position: BlockPosition.middle,           // which corners are rounded
    animationPosition: BlockPosition.middleLeft, // where it animates from
    customAnimation: SlideBlockAnimation(),
    padding: EdgeInsets.all(12),
  ),
)
```

## Right-to-left

Set `DialogConfig(textDirection: TextDirection.rtl)`. The first block of a row is then placed on the right and gets the right-hand corners.

## Frozen rows (non-scrollable rows)

Use `freeze` on `BlockRow` to control whether it stays outside the scrollable section.

- `freeze: true` → always frozen.
- `freeze: false` → never frozen.
- `freeze: null` (default) → automatic: the first row is frozen when it holds a single `BlockText` with `isDialogTitle: true`, and the last row is frozen when it holds only buttons.

Frozen rows are allowed only at the beginning and/or the end of `rows`. A frozen row in the middle fails an assertion in debug mode, and freezing is turned off in release mode.

## Bottom sheet and embedding

```dart
BlockDialog.showSheet(context, rows: rows); // at the bottom, drag down to dismiss

// Inside your own widget:
final controller = BlockDialogController(); // dispose it when done
BlockDialog.buildContent(rows: rows, controller: controller);
```

`buildContent` initializes the controller, plays the entrance animation and shows the error banner by itself.

## Custom blocks

```dart
class RatingController extends BlockCustomController {
  int stars = 0;

  void rate(int value) {
    stars = value;
    notifyListeners();
  }

  @override
  int buildResult() => stars;

  @override
  String? validate() => stars == 0 ? 'Please rate us' : null;
}

BlockCustom<RatingController>(
  blockTag: 'rating',
  blockController: RatingController(),
  builder: (context, dialogController, rating, config) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 1; i <= 5; i++)
        IconButton(
          icon: Icon(i <= rating!.stars ? Icons.star : Icons.star_border),
          onPressed: () => rating.rate(i),
        ),
    ],
  ),
)
```

For a fully custom block, extend `Block` and implement `buildContent`; override `readValue` and `validate` as needed.

## Migrating to 7.0.0

See the [changelog](CHANGELOG.md) for the full list. The most common changes:

- `configs:` → `config:` (the old name still works, deprecated).
- `BlockText(dontExpand: true)` → `BlockText(expand: false)` (old name deprecated).
- Blocks can't be reused across dialogs: build new rows each time.
- `BlockRow` and `BlockOverride` fields are final; use `copyWith` / `const BlockOverride(...)`.
- `BlocksResult.getValue` throws a `StateError` (not an `AssertionError`) when the value is missing or mistyped.
- `setBlockCheckboxEnabled` takes a `bool`, not a `bool?`.

## Example project

See the [`example/`](example) folder for a full working demo of every feature.

---

## Additional information

- **GitHub:** [https://github.com/tripletroop/flutter_block_dialog](https://github.com/tripletroop/flutter_block_dialog)
- **Pub.dev:** [https://pub.dev/packages/block_dialog](https://pub.dev/packages/block_dialog)

### Contributing

1. Fork the repository
2. Create a feature branch
3. Run `dart format lib test`, `flutter analyze` and `flutter test`
4. Submit a pull request, including tests for new features

### Issues

- File issues on [GitHub](https://github.com/tripletroop/flutter_block_dialog/issues)
- Include Flutter/Dart version and error details
- Expect a response within 1–3 business days

## License

MIT License. See [LICENSE](LICENSE) file.
