import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/life/store/widgets/store_status_line_widget.dart';

/// An item on a shelf. It can always be opened, also when it can't be bought.
class StoreItemTileWidget extends StatelessWidget {
  const StoreItemTileWidget({
    super.key,
    required this.item,
    required this.block,
    required this.texts,
    required this.onTap,
  });

  final StoreItem item;

  /// Null when it can be bought.
  final StoreBlock? block;
  final StoreTexts texts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final StoreBlock? block = this.block;
    final bool isLocked = block?.reason == StoreBlockReason.lifeStage;
    final String? status = block == null ? null : texts.block(item, block);
    final String effects = texts.effects(item);
    return Semantics(
      button: true,
      label: _semanticLabel(status),
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: isLocked ? colors.surface : null,
        shape: isLocked
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kBorderRadius),
                side: BorderSide(color: colors.outlineVariant),
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: kPaddingAll16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: kSpacing8,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isLocked
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    Text(
                      texts.cost(item),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: block == null
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (effects.isNotEmpty) ...[
                  kVerticalGap4,
                  Text(effects, style: theme.textTheme.bodySmall),
                ],
                if (block != null) ...[
                  kVerticalGap8,
                  StoreStatusLineWidget(
                    reason: block.reason,
                    text: status!,
                    color: colors.onSurfaceVariant,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel(String? status) {
    final AppLocalizations l10n = texts.l10n;
    final String cost = texts.cost(item);
    return status == null
        ? l10n.storeListMore(item.name, cost)
        : l10n.storeItemSemantics(item.name, cost, status);
  }
}
