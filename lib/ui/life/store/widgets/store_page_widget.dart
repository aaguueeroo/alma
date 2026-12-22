import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_closed_reason.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/providers/store/store_controller.dart';
import 'package:alma/providers/store/store_load_status.dart';
import 'package:alma/providers/store/store_loader.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/life/store/store_view.dart';
import 'package:alma/ui/life/store/widgets/store_exit_widget.dart';
import 'package:alma/ui/life/store/widgets/store_message_host_widget.dart';
import 'package:alma/ui/life/store/widgets/store_message_widget.dart';
import 'package:alma/ui/life/store/widgets/store_money_bar_widget.dart';
import 'package:alma/ui/life/store/widgets/store_notice_widget.dart';
import 'package:alma/ui/shared/loading_widget.dart';

/// The frame of the store's screens: title, money and, while the store is open,
/// the content and the bar at the bottom.
class StorePageWidget extends ConsumerWidget {
  const StorePageWidget({
    super.key,
    required this.title,
    required this.buildBody,
    required this.buildBottomBar,
    this.actions,
    this.isStoreEntrance = false,
  });

  final String title;
  final Widget Function(BuildContext context, StoreView view) buildBody;

  /// May return null for no bar.
  final Widget? Function(BuildContext context, StoreView view) buildBottomBar;
  final List<Widget>? actions;

  /// The other screens go back to the entrance if the store closes.
  final bool isStoreEntrance;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StoreMessageHostWidget(
    builder: (BuildContext context, String? message) =>
        _buildPage(context, ref, message),
  );

  Widget _buildPage(BuildContext context, WidgetRef ref, String? message) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final LifeState? life = ref
        .watch(lifeControllerProvider)
        .currentLife
        ?.state;
    final StoreLoadStatus status = ref.watch(storeLoaderProvider);
    final StoreEngine engine = ref.watch(storeEngineProvider);
    final MoneyFormatter money = ref.watch(moneyFormatterProvider);
    final StoreView? view = _openView(l10n, life, engine, money);
    final Widget? bottomBar = view == null
        ? null
        : buildBottomBar(context, view);
    final Widget page = Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Column(
        children: [
          if (life != null)
            StoreMoneyBarWidget(
              text: l10n.storeMoney(money.format(life.money)),
            ),
          Expanded(
            child: view != null
                ? buildBody(context, view)
                : _buildUnavailable(ref, l10n, engine, life, status),
          ),
          if (message != null) StoreMessageWidget(text: message),
        ],
      ),
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(
              child: Padding(padding: kPaddingAll16, child: bottomBar),
            ),
    );
    if (isStoreEntrance) return page;
    return StoreExitWidget(
      isClosed: life != null && engine.closedReason(life) != null,
      child: page,
    );
  }

  /// Null when the store can't be used now.
  StoreView? _openView(
    AppLocalizations l10n,
    LifeState? life,
    StoreEngine engine,
    MoneyFormatter money,
  ) {
    final StoreCatalogue? catalogue = engine.catalogue;
    if (life == null || catalogue == null) return null;
    if (engine.closedReason(life) != null) return null;
    final StoreHoldings holdings = engine.holdings(life);
    return StoreView(
      life: life,
      engine: engine,
      catalogue: catalogue,
      holdings: holdings,
      texts: StoreTexts(
        l10n: l10n,
        catalogue: catalogue,
        money: money,
        holdings: holdings,
        age: life.age,
      ),
    );
  }

  Widget _buildUnavailable(
    WidgetRef ref,
    AppLocalizations l10n,
    StoreEngine engine,
    LifeState? life,
    StoreLoadStatus status,
  ) {
    final StoreClosedReason? closed = life == null
        ? null
        : engine.closedReason(life);
    if (closed != null) {
      return StoreNoticeWidget(
        message: switch (closed) {
          StoreClosedReason.event => l10n.storeClosedEvent,
          StoreClosedReason.death => l10n.storeClosedDeath,
        },
      );
    }
    if (status == StoreLoadStatus.error) {
      return StoreNoticeWidget(
        message: l10n.storeLoadError,
        buttonLabel: l10n.retry,
        onPressed: ref.read(storeControllerProvider).retryLoading,
      );
    }
    return const LoadingWidget();
  }
}
