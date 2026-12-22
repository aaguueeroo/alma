import 'package:flutter/material.dart';
import 'package:alma/l10n/app_localizations.dart';

/// Placeholder until the game has haptics; then it becomes a real switch.
class HapticsRow extends StatelessWidget {
  const HapticsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    return ListTile(
      enabled: false,
      title: Text(l10n.settingsHaptics),
      trailing: Text(
        l10n.settingsComingSoon,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
