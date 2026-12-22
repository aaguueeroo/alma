import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/l10n/app_localizations.dart';

/// Where a life lives before it takes a home of its own.
class FamilyHomeCardWidget extends StatelessWidget {
  const FamilyHomeCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: kPaddingAll16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kSpacing8,
          children: [
            Text(l10n.storeFamilyHome, style: textTheme.titleMedium),
            Text(l10n.storeFamilyHomeDescription, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
