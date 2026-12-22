import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/settings/settings_controller.dart';

class DebugButtonRow extends ConsumerWidget {
  const DebugButtonRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      title: Text(l10n.settingsDebugButton),
      subtitle: Text(l10n.settingsDebugButtonDetail),
      value: ref.watch(
        settingsControllerProvider.select((AppSettings s) => s.showDebugButton),
      ),
      onChanged: ref
          .read(settingsControllerProvider.notifier)
          .setShowDebugButton,
    );
  }
}
