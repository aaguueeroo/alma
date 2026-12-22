import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/shared/filter_chip_row_widget.dart';

class StoreShelfChipsWidget extends StatelessWidget {
  const StoreShelfChipsWidget({
    super.key,
    required this.selected,
    required this.texts,
    required this.onChanged,
  });

  final StoreShelf selected;
  final StoreTexts texts;
  final ValueChanged<StoreShelf> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChipRowWidget<StoreShelf>(
      labels: {
        for (final StoreShelf shelf in StoreShelf.values)
          shelf: texts.shelf(shelf),
      },
      selected: selected,
      onChanged: onChanged,
      padding: const EdgeInsets.symmetric(
        horizontal: kSpacing16,
        vertical: kSpacing8,
      ),
    );
  }
}
