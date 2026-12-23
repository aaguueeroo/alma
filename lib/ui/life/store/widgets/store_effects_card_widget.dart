import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_effect.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/store_texts.dart';

/// What an item changes each year, in numbers.
class StoreEffectsCardWidget extends StatelessWidget {
  const StoreEffectsCardWidget({
    super.key,
    required this.item,
    required this.texts,
    required this.rival,
  });

  final StoreItem item;
  final StoreTexts texts;

  /// Something owned whose slower health decline doesn't add up with this one.
  final StoreItem? rival;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = texts.l10n;
    final StoreItem? rival = this.rival;
    final bool givesDays = item.effects.any(
      (StoreEffect effect) => effect.type == StoreEffectType.freeDays,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: kPaddingAll16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kSpacing8,
          children: [
            Text(l10n.storeEffectsLabel, style: textTheme.titleSmall),
            for (final StoreEffect effect in item.effects)
              Text(texts.effect(effect), style: textTheme.bodyMedium),
            if (rival != null)
              Text(
                l10n.storeEffectNotAdded(rival.nameInSentence),
                style: textTheme.bodySmall,
              ),
            Text(
              givesDays ? l10n.storeDaysHint : l10n.storeEffectsHint,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
