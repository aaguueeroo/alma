import 'package:alma/core/engine/store/store_home_move.dart';
import 'package:alma/core/engine/store/store_sale.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/store/store_confirmation.dart';
import 'package:alma/ui/life/store/store_texts.dart';
import 'package:alma/ui/life/store/store_view.dart';

/// Writes what the player is asked before buying or letting go of something.
class StoreConfirmationBuilder {
  const StoreConfirmationBuilder(this._view);

  final StoreView _view;

  StoreTexts get _texts => _view.texts;
  AppLocalizations get _l10n => _texts.l10n;

  StoreConfirmation buy(StoreItem item) {
    if (item.isHome) return _move(item);
    if (item.isMembership) return _signUp(item);
    return StoreConfirmation(
      title: _l10n.storeBuyTitle(item.nameWithArticle),
      messages: [
        _l10n.storeBuyMessage(_money(item.price)),
        ..._yearlyCostNotices(item, _l10n.storeUnpaidSoldNotice),
      ],
      confirmLabel: _l10n.storeBuy,
      dismissLabel: _l10n.cancel,
    );
  }

  StoreConfirmation letGo(StoreHolding holding) {
    if (holding.item.isHome) return _leaveHome(holding);
    if (holding.item.isMembership) return _cancelMembership(holding.item);
    return StoreConfirmation(
      title: _l10n.storeSellTitle(holding.item.nameInSentence),
      messages: [
        _l10n.storeSellMessage(
          _money(_view.engine.sellValue(_view.life, holding)),
          _money(holding.owned.pricePaid),
        ),
      ],
      confirmLabel: _l10n.storeSell,
      dismissLabel: _l10n.storeKeep,
    );
  }

  StoreConfirmation _signUp(StoreItem item) => StoreConfirmation(
    title: _l10n.storeSignUpTitle(item.nameWithArticle),
    messages: _yearlyCostNotices(item, _l10n.storeUnpaidCancelledNotice),
    confirmLabel: _l10n.storeSignUp,
    dismissLabel: _l10n.cancel,
  );

  StoreConfirmation _cancelMembership(StoreItem item) => StoreConfirmation(
    title: _l10n.storeCancelMembershipTitle(item.nameInSentence),
    messages: [_l10n.storeCancelMembershipMessage],
    confirmLabel: _l10n.storeCancelMembership,
    dismissLabel: _l10n.storeKeep,
  );

  StoreConfirmation _move(StoreItem home) {
    final StoreHomeMove move = _view.engine.planMove(_view.life, home);
    final StoreItem? oldHome = move.oldHome?.item;
    return StoreConfirmation(
      title: _l10n.storeMoveTitle(home.nameWithArticle),
      messages: [
        if (home.isRentedHome)
          _l10n.storeRentNotice(_money(home.yearlyCost))
        else ...[
          _l10n.storeBuyMessage(_money(home.price)),
          ..._yearlyCostNotices(home, _l10n.storeUnpaidSoldNotice),
        ],
        if (oldHome != null)
          oldHome.isRentedHome
              ? _l10n.storeMoveOldHomeLeft(oldHome.nameInSentence)
              : _l10n.storeMoveOldHomeSold(
                  oldHome.nameInSentence,
                  _money(move.oldHomeAmount),
                ),
      ],
      soldHeader: _l10n.storeMoveSoldHeader,
      soldRows: _soldRows(move),
      keptMessage: move.kept.isEmpty
          ? null
          : _l10n.storeMoveKept(
              _texts.list(
                move.kept
                    .map((StoreHolding kept) => kept.item.nameInSentence)
                    .toList(),
              ),
            ),
      total: move.moneyChange == 0
          ? null
          : _l10n.storeMoneyAfter(_money(_view.life.money + move.moneyChange)),
      confirmLabel: oldHome == null ? _l10n.storeMoveIn : _l10n.storeMoveHome,
      dismissLabel: oldHome == null ? _l10n.cancel : _l10n.storeStay,
    );
  }

  StoreConfirmation _leaveHome(StoreHolding home) {
    final StoreHomeMove move = _view.engine.planMove(_view.life, null);
    final String name = home.item.nameInSentence;
    final bool isRented = home.item.isRentedHome;
    return StoreConfirmation(
      title: isRented
          ? _l10n.storeMoveOutTitle(name)
          : _l10n.storeSellTitle(name),
      messages: [
        if (isRented)
          _l10n.storeMoveOutMessage
        else
          _l10n.storeSellHomeMessage(
            _money(move.oldHomeAmount),
            (_view.catalogue.settings.homeSellingCostShare * 100).round(),
            _money(home.owned.pricePaid),
          ),
        _l10n.storeBackToFamilyHome,
      ],
      soldHeader: _l10n.storeLeaveSoldHeader,
      soldRows: _soldRows(move),
      total: move.sold.isEmpty
          ? null
          : _l10n.storeLeaveTotal(_money(move.salesAmount)),
      confirmLabel: isRented ? _l10n.storeMoveOut : _l10n.storeSell,
      dismissLabel: isRented ? _l10n.storeStay : _l10n.storeKeep,
    );
  }

  List<String> _yearlyCostNotices(StoreItem item, String unpaidNotice) =>
      item.yearlyCost == 0
      ? const []
      : [_l10n.storeYearlyCostNotice(_money(item.yearlyCost)), unpaidNotice];

  List<String> _soldRows(StoreHomeMove move) => move.sold
      .map(
        (StoreSale sale) =>
            _l10n.storeSoldRow(sale.holding.item.name, _money(sale.amount)),
      )
      .toList();

  String _money(int amount) => _texts.money.format(amount);
}
