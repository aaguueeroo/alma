import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/app/theme/app_text_styles.dart';
import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_item_kind.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/store/store_controller.dart';
import 'package:alma/ui/life/store/store_confirmation_builder.dart';
import 'package:alma/ui/life/store/store_message.dart';
import 'package:alma/ui/life/store/store_view.dart';
import 'package:alma/ui/life/store/widgets/store_confirm_dialog_widget.dart';
import 'package:alma/ui/life/store/widgets/store_effects_card_widget.dart';
import 'package:alma/ui/life/store/widgets/store_facts_card_widget.dart';
import 'package:alma/ui/life/store/widgets/store_item_status_widget.dart';
import 'package:alma/ui/life/store/widgets/store_page_widget.dart';
import 'package:alma/ui/shared/empty_message_widget.dart';

/// One item of the store: everything needed to decide whether to buy it.
class StoreItemScreen extends ConsumerWidget {
  const StoreItemScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return StorePageWidget(
      title: l10n.store,
      buildBody: (BuildContext context, StoreView view) {
        final StoreItem? item = view.catalogue.itemById(itemId);
        return SingleChildScrollView(
          padding: kPaddingScreen,
          child: item == null
              ? EmptyMessageWidget(message: l10n.storeShelfEmpty)
              : _buildItem(context, view, item),
        );
      },
      buildBottomBar: (BuildContext context, StoreView view) {
        final StoreItem? item = view.catalogue.itemById(itemId);
        return item == null ? null : _buildBottomBar(context, ref, view, item);
      },
    );
  }

  Widget _buildItem(BuildContext context, StoreView view, StoreItem item) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(item.name, style: textTheme.headlineSmall),
        ),
        kVerticalGap4,
        Text(view.texts.kind(item), style: textTheme.labelMedium),
        kVerticalGap12,
        Text(
          item.description,
          style: AppTextStyles.narrativeBodyLarge(context),
        ),
        kVerticalGap24,
        StoreFactsCardWidget(item: item, texts: view.texts),
        if (item.effects.isNotEmpty) ...[
          kVerticalGap8,
          StoreEffectsCardWidget(
            item: item,
            texts: view.texts,
            rival: view.engine.slowerDeclineRival(view.life, item),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    StoreView view,
    StoreItem item,
  ) {
    final AppLocalizations l10n = view.texts.l10n;
    final StoreBlock? block = view.engine.blockFor(view.life, item);
    if (block == null) {
      return ElevatedButton(
        onPressed: () => _buy(context, ref, view, item),
        child: Text(switch (item.kind) {
          StoreItemKind.rentedHome => l10n.storeRent,
          StoreItemKind.membership => l10n.storeSignUp,
          StoreItemKind.ownedHome || StoreItemKind.object => l10n.storeBuy,
        }),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StoreItemStatusWidget(
          reason: block.reason,
          text: view.texts.block(item, block),
        ),
        if (block.reason.isAlreadyYours) ...[
          kVerticalGap8,
          OutlinedButton(
            onPressed: () => _openMyThings(context),
            child: Text(l10n.storeMyThings),
          ),
        ],
      ],
    );
  }

  Future<void> _buy(
    BuildContext context,
    WidgetRef ref,
    StoreView view,
    StoreItem item,
  ) async {
    final bool confirmed = await StoreConfirmDialogWidget.show(
      context,
      StoreConfirmationBuilder(view).buy(item),
    );
    if (!confirmed || !context.mounted) return;
    final String? message = ref.read(storeControllerProvider).buy(item);
    if (message == null) return;
    showStoreMessage(context, message);
    if (context.canPop()) context.pop();
  }

  /// My Things answers true when the player asked to go back to the shelves.
  Future<void> _openMyThings(BuildContext context) async {
    final bool? goToStore = await context.push<bool>('/life/store/my-things');
    if (goToStore == true && context.mounted && context.canPop()) context.pop();
  }
}
