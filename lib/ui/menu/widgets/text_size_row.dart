import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/core/models/settings/text_size.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/settings/settings_controller.dart';

class TextSizeRow extends ConsumerWidget {
  const TextSizeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextSize selected = ref.watch(
      settingsControllerProvider.select((AppSettings s) => s.textSize),
    );
    return Padding(
      padding: kPaddingAll16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.settingsTextSize,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          kVerticalGap8,
          SegmentedButton<TextSize>(
            expandedInsets: EdgeInsets.zero,
            showSelectedIcon: false,
            // The default fill is the card's own colour.
            style: SegmentedButton.styleFrom(
              // Keeps each label on one line on small phones with Large text.
              padding: const EdgeInsets.symmetric(horizontal: kSpacing4),
              selectedBackgroundColor: colorScheme.primary,
              selectedForegroundColor: colorScheme.onPrimary,
            ),
            segments: <ButtonSegment<TextSize>>[
              for (final TextSize size in TextSize.values)
                ButtonSegment<TextSize>(
                  value: size,
                  label: Text(_label(l10n, size), textAlign: TextAlign.center),
                ),
            ],
            selected: <TextSize>{selected},
            onSelectionChanged: (Set<TextSize> selection) => ref
                .read(settingsControllerProvider.notifier)
                .setTextSize(selection.single),
          ),
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, TextSize size) {
    return switch (size) {
      TextSize.small => l10n.settingsTextSizeSmall,
      TextSize.normal => l10n.settingsTextSizeDefault,
      TextSize.large => l10n.settingsTextSizeLarge,
    };
  }
}
