import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/life/store/widgets/store_fact_row_widget.dart';

/// What an item costs, how long it lasts and the spaces it has or takes.
class StoreFactsCardWidget extends StatelessWidget {
  const StoreFactsCardWidget({
    super.key,
    required this.item,
    required this.texts,
  });

  final StoreItem item;
  final StoreTexts texts;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = texts.l10n;
    final TextStyle? hintStyle = Theme.of(context).textTheme.bodySmall;
    final int? lastsYears = item.lastsYears;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: kPaddingAll16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kSpacing8,
          children: [
            if (item.price > 0)
              StoreFactRowWidget(
                label: l10n.storePriceLabel,
                value: texts.money.format(item.price),
              ),
            if (item.yearlyCost > 0)
              StoreFactRowWidget(
                label: texts.yearlyCostLabel(item),
                value: texts.yearlyCost(item),
              ),
            if (lastsYears != null)
              StoreFactRowWidget(
                label: l10n.storeLastsLabel,
                value: l10n.storeLastsYears(lastsYears),
              ),
            if (item.isHome) ...[
              StoreFactRowWidget(
                label: l10n.storeSpacesLabel,
                value: l10n.storeHomeSpaces(item.spaces),
              ),
              Text(l10n.storeSpacesHint, style: hintStyle),
            ],
            if (item.spacesNeeded > 0)
              StoreFactRowWidget(
                label: l10n.storeSpacesLabel,
                value: l10n.storeTakesSpaces(item.spacesNeeded),
              ),
            if (item.requiredHomeKind != null)
              Text(texts.homeKindNeeded(item), style: hintStyle),
          ],
        ),
      ),
    );
  }
}
