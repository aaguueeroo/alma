import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/store/store_controller.dart';
import 'package:alma/ui/life/store/store_confirmation_builder.dart';
import 'package:alma/ui/life/store/store_view.dart';
import 'package:alma/ui/life/store/widgets/family_home_card_widget.dart';
import 'package:alma/ui/life/store/widgets/owned_item_card_widget.dart';
import 'package:alma/ui/life/store/widgets/store_confirm_dialog_widget.dart';
import 'package:alma/ui/life/store/widgets/store_message_host_widget.dart';
import 'package:alma/ui/life/store/widgets/store_page_widget.dart';
import 'package:alma/ui/shared/empty_message_widget.dart';

/// What the life owns, what it costs to keep, and where to let go of it.
class MyThingsScreen extends ConsumerWidget {
  const MyThingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StorePageWidget(
      title: AppLocalizations.of(context)!.storeMyThings,
      buildBody: (BuildContext context, StoreView view) =>
          _buildThings(context, ref, view),
      buildBottomBar: (_, _) => null,
    );
  }

  Widget _buildThings(BuildContext context, WidgetRef ref, StoreView view) {
    final AppLocalizations l10n = view.texts.l10n;
    final StoreHoldings holdings = view.holdings;
    final StoreHolding? home = holdings.home;
    Widget card(StoreHolding holding) => OwnedItemCardWidget(
      key: ValueKey<String>(holding.item.id),
      holding: holding,
      view: view,
      onLetGo: () => _letGo(context, ref, view, holding),
    );
    return ListView(
      padding: kPaddingScreen,
      children: [
        Text(
          holdings.yearlyCost == 0
              ? l10n.storeNoYearlyCosts
              : l10n.storeTotalYearlyCost(
                  view.texts.money.format(holdings.yearlyCost),
                ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ..._buildSection(context, l10n.storeMyHome, [
          home == null ? const FamilyHomeCardWidget() : card(home),
        ]),
        ..._buildSection(
          context,
          l10n.storeMyObjects,
          holdings.objects.map(card).toList(),
        ),
        ..._buildSection(
          context,
          l10n.storeMyMemberships,
          holdings.memberships.map(card).toList(),
        ),
        if (holdings.items.isEmpty) ...[
          kVerticalGap24,
          EmptyMessageWidget(message: l10n.storeMyThingsEmpty),
          kVerticalGap16,
          OutlinedButton(
            onPressed: () => context.pop(true),
            child: Text(l10n.storeGoToStore),
          ),
        ],
      ],
    );
  }

  /// Nothing at all when the section has no cards.
  List<Widget> _buildSection(
    BuildContext context,
    String title,
    List<Widget> cards,
  ) {
    if (cards.isEmpty) return const [];
    return [
      kVerticalGap24,
      Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      for (final (int index, Widget card) in cards.indexed) ...[
        index == 0 ? kVerticalGap12 : kVerticalGap8,
        card,
      ],
    ];
  }

  Future<void> _letGo(
    BuildContext context,
    WidgetRef ref,
    StoreView view,
    StoreHolding holding,
  ) async {
    final bool confirmed = await StoreConfirmDialogWidget.show(
      context,
      StoreConfirmationBuilder(view).letGo(holding),
    );
    if (!confirmed || !context.mounted) return;
    final String? message = ref
        .read(storeControllerProvider)
        .letGo(holding.item);
    if (message != null) StoreMessageHostWidget.show(context, message);
  }
}
