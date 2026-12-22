import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/app/theme/theme_data.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/menu/widgets/debug_button_row.dart';
import 'package:alma/ui/menu/widgets/delete_all_data_row.dart';
import 'package:alma/ui/menu/widgets/haptics_row.dart';
import 'package:alma/ui/menu/widgets/settings_group.dart';
import 'package:alma/ui/menu/widgets/text_size_row.dart';
import 'package:alma/ui/menu/widgets/version_footer.dart';
import 'package:alma/ui/shared/back_button_leading.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.canDeleteData = true});

  /// False inside a life: deleting the life being played would leave the life
  /// screen without its data.
  final bool canDeleteData;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final EdgeInsets padding =
        Theme.of(context).extension<AppThemeExtension>()?.screenPadding ??
        kPaddingAll24;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButtonLeading(),
        title: Text(l10n.settings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: padding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SettingsGroup(
                    label: l10n.settingsGroupReading,
                    child: const TextSizeRow(),
                  ),
                  SettingsGroup(
                    label: l10n.settingsGroupFeel,
                    child: const HapticsRow(),
                  ),
                  SettingsGroup(
                    label: l10n.settingsGroupTesting,
                    child: const DebugButtonRow(),
                  ),
                  if (canDeleteData)
                    SettingsGroup(
                      label: l10n.settingsGroupData,
                      child: const DeleteAllDataRow(),
                    ),
                  const VersionFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
