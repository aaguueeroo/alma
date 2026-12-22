import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_data_controller.dart';
import 'package:alma/ui/shared/confirm_dialog.dart';

class DeleteAllDataRow extends ConsumerWidget {
  const DeleteAllDataRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    return ListTile(
      title: Text(
        l10n.settingsDeleteAllData,
        style: TextStyle(color: theme.colorScheme.error),
      ),
      subtitle: Text(
        l10n.settingsDeleteAllDataDetail,
        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
      ),
      onTap: () => _confirmAndDelete(context, ref, l10n),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    // Read before waiting: the player may leave the screen meanwhile.
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final GameDataController controller = ref.read(gameDataControllerProvider);
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: l10n.settingsDeleteAllDataConfirmTitle,
      message: l10n.settingsDeleteAllDataConfirmMessage,
      confirmLabel: l10n.delete,
    );
    if (!confirmed) return;
    final bool deleted = await controller.deleteAllData();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          deleted ? l10n.settingsDataDeleted : l10n.settingsDataDeleteError,
        ),
      ),
    );
  }
}
