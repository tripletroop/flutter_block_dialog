import 'package:block_dialog/block_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BlocksResult stores values and provides typed access', () {
    const result = BlocksResult<Map<String, dynamic>>(
      dismissReason: DismissReason.button,
      values: {'name': 'Ali', 'age': 30},
    );

    expect(result.dismissedByButton, isTrue);
    expect(result.dismissedByCancel, isFalse);
    expect(result.dismissedByCode, isFalse);

    expect(result.getValue<String>(blockTag: 'name'), 'Ali');
    expect(result.getValue<int>(blockTag: 'age'), 30);
  });

  test('BlocksResult throws on incorrect type', () {
    const result = BlocksResult<void>(
      dismissReason: DismissReason.programmatic,
      values: {'age': 30},
    );

    expect(
      () => result.getValue<String>(blockTag: 'age'),
      throwsA(isA<StateError>()),
    );
  });

  test('tryGetValue and getValueOr tolerate missing or mistyped values', () {
    const result = BlocksResult<void>(
      dismissReason: DismissReason.button,
      values: {'age': 30},
    );

    expect(result.tryGetValue<int>('age'), 30);
    expect(result.tryGetValue<String>('age'), isNull);
    expect(result.tryGetValue<String>('missing'), isNull);
    expect(result.getValueOr<String>('age', 'none'), 'none');
    expect(result.read(const BlockTag<int>('age')), 30);
  });

  test('cast keeps a matching payload and drops a mismatched one', () {
    const result = BlocksResult<Object?>(
      dismissReason: DismissReason.button,
      values: {},
      payload: 'yes',
    );

    expect(result.cast<String>().payload, 'yes');
    expect(result.cast<int>().payload, isNull);
  });
}
