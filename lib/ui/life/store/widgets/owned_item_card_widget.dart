import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/life/store/store_view.dart';
import 'package:alma/ui/life/store/widgets/home_spaces_widget.dart';
import 'package:alma/ui/life/store/widgets/store_fact_row_widget.dart';

/// Something the life owns, with the button to sell it, cancel it or move out.
class OwnedItemCardWidget extends StatelessWidget {
  const OwnedItemCardWidget({
    super.key,
    required this.holding,
    required this.view,
    required this.onLetGo,
  });

  final StoreHolding holding;
  final StoreView view;
  final VoidCallback onLetGo;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final StoreTexts texts = view.texts;
    final AppLocalizations l10n = texts.l10n;
    final StoreItem item = holding.item;
    final String effects = texts.effects(item);
    final int? yearsLeft = holding.yearsLeft(view.life.currentYear);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: kPaddingAll16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kSpacing8,
          children: [
            Text(item.name, style: textTheme.titleMedium),
            if (effects.isNotEmpty) Text(effects, style: textTheme.bodySmall),
            if (item.isHome) HomeSpacesWidget(holdings: view.holdings),
            if (item.spacesNeeded > 0)
              Text(
                l10n.storeTakesSpaces(item.spacesNeeded),
                style: textTheme.bodySmall,
              ),
            if (item.yearlyCost > 0)
              StoreFactRowWidget(
                label: texts.yearlyCostLabel(item),
                value: texts.yearlyCost(item),
              ),
            if (yearsLeft != null)
              Text(l10n.storeYearsLeft(yearsLeft), style: textTheme.bodySmall),
            _buildLastRow(l10n, textTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildLastRow(AppLocalizations l10n, TextTheme textTheme) {
    final StoreItem item = holding.item;
    final bool canBeSold = !item.isMembership && !item.isRentedHome;
    final (String label, String semanticLabel) = item.isMembership
        ? (
            l10n.storeCancelMembership,
            l10n.storeCancelSemantics(item.nameInSentence),
          )
        : item.isRentedHome
        ? (l10n.storeMoveOut, l10n.storeMoveOutSemantics(item.nameInSentence))
        : (l10n.storeSell, l10n.storeSellSemantics(item.nameInSentence));
    return Wrap(
      alignment: canBeSold ? WrapAlignment.spaceBetween : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: kSpacing8,
      runSpacing: kSpacing8,
      children: [
        if (canBeSold)
          Text(
            l10n.storeSellsFor(
              view.texts.money.format(
                view.engine.sellValue(view.life, holding),
              ),
            ),
            style: textTheme.bodySmall,
          ),
        Semantics(
          button: true,
          label: semanticLabel,
          excludeSemantics: true,
          onTap: onLetGo,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(kButtonMinWidth, kButtonHeight),
            ),
            onPressed: onLetGo,
            child: Text(label),
          ),
        ),
      ],
    );
  }
}
