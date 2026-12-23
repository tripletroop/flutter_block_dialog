import 'package:flutter/foundation.dart';

/// Why a block dialog was closed.
enum DismissReason {
  /// Dismissed by a block button.
  button,

  /// Dismissed by tapping outside, the back button, or the Escape key.
  canceled,

  /// Dismissed programmatically, e.g. with [BlockDialogController.close].
  programmatic,
}

/// A typed key for a block's value.
///
/// Declare a tag once and use it both when building the block and when
/// reading the result, so the value type is checked by the compiler:
///
/// ```dart
/// const emailTag = BlockTag<String>('email');
///
/// BlockTextField(blockTag: emailTag.name);
/// ...
/// final String? email = result.read(emailTag);
/// ```
@immutable
class BlockTag<V> {
  /// Create a typed tag named [name].
  const BlockTag(this.name);

  /// The string used as `blockTag` on the block.
  final String name;

  @override
  bool operator ==(Object other) => other is BlockTag<V> && other.name == name;

  @override
  int get hashCode => Object.hash(V, name);

  @override
  String toString() => 'BlockTag<$V>($name)';
}

/// Result returned from a dialog interaction.
///
/// [T] is the type of the [payload], usually set by a [BlockButton].
class BlocksResult<T> {
  /// Create a result.
  const BlocksResult({
    required this.dismissReason,
    required this.values,
    this.payload,
  });

  /// Why the dialog was dismissed.
  final DismissReason dismissReason;

  /// Values of the blocks, keyed by their `blockTag`.
  ///
  /// Blocks without a tag, blocks that produce no value (text, buttons,
  /// spacers) and hidden blocks are not included.
  final Map<String, dynamic> values;

  /// Optional payload (commonly set by buttons).
  final T? payload;

  /// Typed getter for a value stored under [blockTag].
  ///
  /// Throws a [StateError] when the value is missing or has another type.
  /// Use [tryGetValue] or [getValueOr] when the value may be absent.
  V getValue<V>({required String blockTag}) {
    final value = values[blockTag];
    if (value is V) return value;
    throw StateError(
      'BlocksResult: value for "$blockTag" is not of type $V '
      '(actual: ${value.runtimeType}).',
    );
  }

  /// The value stored under [blockTag], or null when it is missing or has
  /// another type.
  V? tryGetValue<V>(String blockTag) {
    final value = values[blockTag];
    return value is V ? value : null;
  }

  /// The value stored under [blockTag], or [fallback] when it is missing or
  /// has another type.
  V getValueOr<V>(String blockTag, V fallback) {
    final value = values[blockTag];
    return value is V ? value : fallback;
  }

  /// The value for a typed [tag], or null when it is missing.
  V? read<V>(BlockTag<V> tag) => tryGetValue<V>(tag.name);

  /// Whether the dialog was closed by a [BlockButton].
  bool get dismissedByButton => dismissReason == DismissReason.button;

  /// Whether the dialog was closed by the barrier, back button or Escape.
  bool get dismissedByCancel => dismissReason == DismissReason.canceled;

  /// Whether the dialog was closed from code.
  bool get dismissedByCode => dismissReason == DismissReason.programmatic;

  /// Copy this result with a different [dismissReason] and/or [payload].
  BlocksResult<T> copyWith({DismissReason? dismissReason, T? payload}) {
    return BlocksResult<T>(
      dismissReason: dismissReason ?? this.dismissReason,
      values: values,
      payload: payload ?? this.payload,
    );
  }

  /// Convert this result to a result whose payload type is [R].
  ///
  /// A payload that is not an [R] is dropped (and reported in debug mode),
  /// so the dialog can always close.
  BlocksResult<R> cast<R>() {
    final current = payload;
    if (current != null && current is! R) {
      assert(() {
        debugPrint(
          'block_dialog: payload of type ${current.runtimeType} is not a $R. '
          'It was dropped. Make the BlockButton payload match the type '
          'passed to BlockDialog.show<$R>().',
        );
        return true;
      }());
    }
    return BlocksResult<R>(
      dismissReason: dismissReason,
      values: values,
      payload: current is R ? current : null,
    );
  }

  @override
  String toString() =>
      'BlocksResult(dismissReason: $dismissReason, values: $values, '
      'payload: $payload)';
}
