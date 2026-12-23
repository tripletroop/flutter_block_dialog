import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/blocks/block.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-select block: a wrap of filter chips. Its value is the list of
/// selected options, in the order of [options].
class BlockChips<T> extends Block {
  /// Create a chip group.
  BlockChips({
    required List<T> options,
    Iterable<T> initialValues = const [],
    this.labelBuilder,
    this.title,
    this.minSelected = 0,
    this.maxSelected,
    this.requiredMessage,
    this.onChanged,
    this.spacing = 8,
    this.textStyle,
    super.flex = 1,
    super.blockTag,
    super.override,
    super.minHeight,
    super.visible,
  }) : assert(options.isNotEmpty, 'options must not be empty'),
       assert(
         initialValues.every(options.contains),
         'initialValues must all be options',
       ),
       assert(maxSelected == null || maxSelected >= minSelected),
       options = List<T>.unmodifiable(options),
       _selected = ValueNotifier(Set<T>.of(initialValues));

  /// Options to choose from.
  final List<T> options;

  /// Text of an option. Defaults to `option.toString()`.
  final String Function(T option)? labelBuilder;

  /// Optional text above the chips.
  final String? title;

  /// Fewest options that must be selected for [validate] to pass.
  final int minSelected;

  /// Most options that can be selected, or null for no limit. Once reached,
  /// unselected chips are disabled.
  final int? maxSelected;

  /// Message returned by [validate] when fewer than [minSelected] options
  /// are selected.
  final String? requiredMessage;

  /// Called after the user changes the selection.
  final void Function(List<T> selected, BlockDialogController controller)?
  onChanged;

  /// Space between chips.
  final double spacing;

  /// Extra style for chip labels and the title.
  final TextStyle? textStyle;

  final ValueNotifier<Set<T>> _selected;

  /// The selected options, in the order of [options].
  List<T> get selected =>
      List<T>.unmodifiable(options.where(_selected.value.contains));

  /// Select exactly [values] (unknown values are ignored).
  void setSelected(Iterable<T> values) {
    _selected.value = values.where(options.contains).toSet();
  }

  /// Select or unselect [option]. Returns false when it is not an option or
  /// [maxSelected] is reached.
  bool toggle(T option) {
    if (!options.contains(option)) return false;
    final next = Set<T>.of(_selected.value);
    if (!next.remove(option)) {
      final limit = maxSelected;
      if (limit != null && next.length >= limit) return false;
      next.add(option);
    }
    _selected.value = next;
    return true;
  }

  @override
  List<T> readValue() => selected;

  @override
  String? validate() {
    if (_selected.value.length < minSelected) {
      return requiredMessage ??
          (minSelected == 1
              ? 'Please choose at least one option.'
              : 'Please choose at least $minSelected options.');
    }
    return null;
  }

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget buildContent(
    BuildContext context,
    BlockDialogController controller,
    DialogConfig configs,
  ) {
    final style = (configs.textStyle ?? const TextStyle()).merge(textStyle);
    return ValueListenableBuilder<Set<T>>(
      valueListenable: _selected,
      builder: (context, selectedSet, _) {
        final limit = maxSelected;
        final full = limit != null && selectedSet.length >= limit;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: style.merge(
                        const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              Wrap(
                spacing: spacing,
                runSpacing: spacing / 2,
                children: [
                  for (final option in options)
                    FilterChip(
                      label: Text(
                        labelBuilder?.call(option) ?? option.toString(),
                        style: style,
                      ),
                      selected: selectedSet.contains(option),
                      onSelected: full && !selectedSet.contains(option)
                          ? null
                          : (_) {
                              if (toggle(option)) {
                                onChanged?.call(selected, controller);
                              }
                            },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
