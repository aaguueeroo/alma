import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/settings/app_version_provider.dart';

/// The game's version. Empty until it is known, or if it can't be read.
class VersionFooter extends ConsumerWidget {
  const VersionFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PackageInfo? info = ref.watch(appVersionProvider).value;
    if (info == null) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    return Text(
      AppLocalizations.of(
        context,
      )!.settingsVersion(info.version, info.buildNumber),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
