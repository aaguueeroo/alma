import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// Chips to choose one option. The row scrolls sideways and grows with the text.
class FilterChipRowWidget<T> extends StatelessWidget {
  const FilterChipRowWidget({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.padding,
  });

  /// The options and their texts, in order.
  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: kSpacing8,
        children: [
          for (final MapEntry<T, String> option in labels.entries)
            FilterChip(
              label: Text(option.value),
              selected: selected == option.key,
              onSelected: (_) => onChanged(option.key),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      ),
    );
  }
}
