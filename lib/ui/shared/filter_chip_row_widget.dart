import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// Chips to choose one option. The row scrolls sideways, grows with the text and
/// keeps the selected chip in sight.
class FilterChipRowWidget<T> extends StatefulWidget {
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
  State<FilterChipRowWidget<T>> createState() => _FilterChipRowWidgetState<T>();
}

class _FilterChipRowWidgetState<T> extends State<FilterChipRowWidget<T>> {
  final Map<T, GlobalKey> _chipKeys = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Again each time the screen comes back to the top.
    if (ModalRoute.isCurrentOf(context) ?? true) _revealAfterLayout();
  }

  @override
  void didUpdateWidget(FilterChipRowWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) _revealAfterLayout();
  }

  @override
  Widget build(BuildContext context) {
    // The chips change size with the text and while their check mark appears.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _revealSelected();
        return false;
      },
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        child: Row(
          spacing: kSpacing8,
          children: [
            for (final MapEntry<T, String> option in widget.labels.entries)
              FilterChip(
                key: _chipKeys.putIfAbsent(option.key, GlobalKey.new),
                label: Text(option.value),
                selected: widget.selected == option.key,
                onSelected: (_) => widget.onChanged(option.key),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
      ),
    );
  }

  void _revealAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());

  void _revealSelected() {
    final BuildContext? chip = _chipKeys[widget.selected]?.currentContext;
    final RenderObject? box = chip?.findRenderObject();
    if (!mounted || chip == null || box == null) return;
    // Only this row, not what it may be inside of.
    Scrollable.of(chip).position.ensureVisible(box, alignment: 0.5);
  }
}
