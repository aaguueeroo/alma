import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/widgets/store_status_line_widget.dart';

/// Takes the place of the buy button when an item can't be bought, to say why.
class StoreItemStatusWidget extends StatelessWidget {
  const StoreItemStatusWidget({
    super.key,
    required this.reason,
    required this.text,
  });

  final StoreBlockReason reason;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: kPaddingAll16,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: StoreStatusLineWidget(
        reason: reason,
        text: text,
        color: theme.colorScheme.onSurface,
        style: theme.textTheme.bodyMedium,
        iconLabel: reason == StoreBlockReason.lifeStage
            ? AppLocalizations.of(context)!.storeItemLocked
            : null,
      ),
    );
  }
}
