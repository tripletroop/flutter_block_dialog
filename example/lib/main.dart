import 'package:block_dialog/block_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BlockDialogExampleApp());
}

/// The main example application.
class BlockDialogExampleApp extends StatelessWidget {
  /// Create the app.
  const BlockDialogExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Block Dialog Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      // In dark mode the dialogs take their colors from the color scheme
      // automatically. Add a BlockDialogTheme extension to customize them.
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const ExampleHome(),
    );
  }
}

/// Typed tags: one declaration, used to build the block and read the result.
const _emailTag = BlockTag<String>('email');
const _passwordTag = BlockTag<String>('password');
const _rememberTag = BlockTag<bool>('remember');
const _actionTag = BlockTag<String>('action');

/// The home screen with one button per example.
class ExampleHome extends StatelessWidget {
  /// Create the home screen.
  const ExampleHome({super.key});

  /// A full-width banner that ignores the dialog's corner layout.
  BlockRow adRow(BuildContext context) {
    return BlockRow(
      ignoreInPositionResolving: true,
      width: MediaQuery.sizeOf(context).width,
      blocks: [
        BlockCustom(
          matchDialogTheme: false,
          override: BlockOverride(
            animationPosition: BlockPosition.top,
            customAnimation: BlockAnimation.slide(distanceMultiplier: 2),
          ),
          builder: (context, dialogController, blockController, configs) =>
              Container(
                height: 50,
                color: Colors.blue[50],
                child: const Center(child: Text('Banner Ad Placeholder')),
              ),
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await BlockDialog.confirm(
      context,
      title: 'Delete photo?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (context.mounted) _showResult(context, 'Confirmed: $confirmed');
  }

  Future<void> _prompt(BuildContext context) async {
    final name = await BlockDialog.prompt(
      context,
      title: 'Rename',
      hintText: 'New name',
      validator: (value) => value.trim().isEmpty ? 'Name is required' : null,
    );
    if (context.mounted) _showResult(context, 'Name: $name');
  }

  Future<void> _loginForm(BuildContext context) async {
    final result = await BlockDialog.show<String>(
      context,
      config: const DialogConfig(animationDuration: Duration(seconds: 1)),
      rows: [
        adRow(context),
        BlockRow(blocks: [BlockText('User Form', isDialogTitle: true)]),
        BlockRow(
          blocks: [
            BlockTextField(
              override: const BlockOverride(
                animationPosition: BlockPosition.middleLeft,
              ),
              blockTag: _emailTag.name,
              hintText: 'Please enter your Email',
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
                  value.contains('@') ? null : 'Please enter a valid email',
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockTextField(
              override: const BlockOverride(
                animationPosition: BlockPosition.middleRight,
              ),
              blockTag: _passwordTag.name,
              hintText: 'Please enter your Password',
              obscureText: true,
              validator: (value) => value.length < 6
                  ? 'Password must be at least 6 characters'
                  : null,
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockRadioGroup<String>(
              override: const BlockOverride(
                animationPosition: BlockPosition.middleLeft,
              ),
              blockTag: _actionTag.name,
              options: const ['Log In', 'Sign Up'],
              initialValue: 'Log In',
              onChanged: (value, controller) {
                controller.setBlockButtonLabel('button', value);
              },
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockCheckbox(blockTag: _rememberTag.name, label: 'Remember me'),
          ],
        ),
        BlockRow(
          blocks: [
            BlockButton(label: 'Cancel'),
            BlockButton(
              label: 'Log In',
              blockTag: 'button',
              isPositive: true,
              payload: 'submitted',
              // Runs every validator; invalid fields shake and the first
              // error is shown in the banner.
              validateBlocks: true,
              onPressed: (_, _) =>
                  Future<void>.delayed(const Duration(seconds: 1)),
            ),
          ],
        ),
      ],
    );
    if (result == null || !context.mounted) return;
    if (!result.dismissedByButton || result.payload != 'submitted') {
      _showResult(context, 'Canceled');
      return;
    }
    _showResult(
      context,
      'Email: ${result.read(_emailTag)}, '
      'Remember me: ${result.read(_rememberTag)}, '
      'Action: ${result.read(_actionTag)}',
    );
  }

  Future<void> _survey(BuildContext context) async {
    final result = await BlockDialog.show<void>(
      context,
      rows: [
        BlockRow(blocks: [BlockIcon(Icons.poll_outlined)]),
        BlockRow(blocks: [BlockText('Quick survey', isDialogTitle: true)]),
        BlockRow(
          blocks: [
            BlockDropdown<String>(
              blockTag: 'source',
              title: 'How did you find us?',
              hintText: 'Choose one',
              options: const ['Search', 'A friend', 'Other'],
              isRequired: true,
              // Show the free-text field only for "Other".
              onChanged: (value, controller) =>
                  controller.setBlockVisible('other', value == 'Other'),
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockTextField(
              blockTag: 'other',
              hintText: 'Tell us more',
              visible: false,
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockChips<String>(
              blockTag: 'topics',
              title: 'Topics you like',
              options: const ['Flutter', 'Dart', 'Design', 'Testing'],
              minSelected: 1,
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockSlider(
              blockTag: 'score',
              title: 'Score',
              min: 0,
              max: 10,
              divisions: 10,
              initialValue: 7,
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockDatePicker(
              blockTag: 'date',
              label: 'Best day to call',
              hintText: 'Pick a date',
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 60)),
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockSwitch(
              blockTag: 'newsletter',
              label: 'Send me the newsletter',
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockButton(label: 'Skip'),
            BlockButton(label: 'Send', isPositive: true, validateBlocks: true),
          ],
        ),
      ],
    );
    if (result != null && context.mounted) {
      _showResult(context, result.values.toString());
    }
  }

  Future<void> _wizard(BuildContext context) async {
    List<BlockRow> step2() => [
      BlockRow(blocks: [BlockText('Step 2 of 2', isDialogTitle: true)]),
      BlockRow(
        blocks: [
          BlockTimePicker(
            blockTag: 'time',
            label: 'Delivery time',
            hintText: 'Pick a time',
            isRequired: true,
          ),
        ],
      ),
      BlockRow(
        blocks: [
          BlockButton(label: 'Finish', isPositive: true, validateBlocks: true),
        ],
      ),
    ];

    final result = await BlockDialog.show<void>(
      context,
      rows: [
        BlockRow(blocks: [BlockText('Step 1 of 2', isDialogTitle: true)]),
        BlockRow(
          blocks: [
            BlockTextField(
              blockTag: 'address',
              hintText: 'Delivery address',
              validator: (value) =>
                  value.isEmpty ? 'Address is required' : null,
            ),
          ],
        ),
        BlockRow(
          blocks: [
            BlockButton(
              label: 'Next',
              isPositive: true,
              closeOnPress: false,
              validateBlocks: true,
              onPressed: (_, controller) => controller.replaceRows(step2()),
            ),
          ],
        ),
      ],
    );
    if (result != null && context.mounted) {
      _showResult(context, result.values.toString());
    }
  }

  Future<void> _upload(BuildContext context) async {
    await BlockDialog.showSheet<void>(
      context,
      rows: [
        BlockRow(blocks: [BlockText('Uploading', isDialogTitle: true)]),
        BlockRow(
          blocks: [BlockProgress(blockTag: 'progress', label: 'Starting…')],
        ),
        BlockRow(
          blocks: [
            BlockButton(
              label: 'Start',
              isPositive: true,
              closeOnPress: false,
              onPressed: (_, controller) async {
                final progress = controller.block<BlockProgress>('progress')!;
                for (var i = 1; i <= 10; i++) {
                  await Future<void>.delayed(const Duration(milliseconds: 150));
                  if (progress.isDisposed) return;
                  progress
                    ..setProgress(i / 10)
                    ..setLabel('${i * 10}%');
                }
                await controller.close();
              },
            ),
          ],
        ),
      ],
    );
  }

  void _showResult(BuildContext context, String result) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  @override
  Widget build(BuildContext context) {
    final examples = <String, Future<void> Function(BuildContext)>{
      'Confirm (preset)': _confirm,
      'Prompt (preset)': _prompt,
      'User Form Dialog': _loginForm,
      'Survey (new blocks)': _survey,
      'Two-step wizard': _wizard,
      'Bottom sheet with progress': _upload,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Block Dialog Example')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final entry in examples.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ElevatedButton(
                  child: Text(entry.key),
                  onPressed: () => entry.value(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
