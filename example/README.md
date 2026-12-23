# block_dialog example

A demo app for [block_dialog](https://pub.dev/packages/block_dialog). Each button opens one example:

| Button | Shows |
| --- | --- |
| Confirm (preset) | `BlockDialog.confirm` with a destructive action |
| Prompt (preset) | `BlockDialog.prompt` with a validator |
| User Form Dialog | Text fields with validators, a radio group that renames the submit button, a checkbox, `validateBlocks`, an async button with a spinner, typed `BlockTag`s, and a full-width banner row |
| Survey (new blocks) | `BlockIcon`, `BlockDropdown` that shows a hidden field (`setBlockVisible`), `BlockChips`, `BlockSlider`, `BlockDatePicker`, `BlockSwitch` |
| Two-step wizard | `controller.replaceRows` keeping values across steps, `BlockTimePicker` |
| Bottom sheet with progress | `BlockDialog.showSheet`, `BlockProgress`, `controller.close()` |

The app follows the system light/dark mode; dialogs pick their colors from the theme.

Run it with `flutter run`, and the integration tests with `flutter test integration_test`.
