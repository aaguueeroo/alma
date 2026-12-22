import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/l10n/app_localizations.dart';

/// The used and free spaces of the home: a square for each one, and in words.
class HomeSpacesWidget extends StatelessWidget {
  const HomeSpacesWidget({super.key, required this.holdings});

  final StoreHoldings holdings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextStyle? style = Theme.of(context).textTheme.bodySmall;
    if (holdings.totalSpaces == 0) {
      return Text(l10n.storeNoSpaces, style: style);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Wrap(
            spacing: kSpacing4,
            runSpacing: kSpacing4,
            children: [
              for (int i = 0; i < holdings.totalSpaces; i++)
                _SpaceSquare(isUsed: i < holdings.usedSpaces),
            ],
          ),
        ),
        kVerticalGap4,
        Text(
          l10n.storeSpacesUsed(
            holdings.usedSpaces,
            holdings.totalSpaces,
            holdings.freeSpaces,
          ),
          style: style,
        ),
      ],
    );
  }
}

class _SpaceSquare extends StatelessWidget {
  const _SpaceSquare({required this.isUsed});

  final bool isUsed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      width: kHomeSpaceSize,
      height: kHomeSpaceSize,
      decoration: BoxDecoration(
        color: isUsed ? colors.secondary : null,
        border: isUsed ? null : Border.all(color: colors.onSurfaceVariant),
        borderRadius: BorderRadius.circular(kHomeSpaceRadius),
      ),
    );
  }
}
