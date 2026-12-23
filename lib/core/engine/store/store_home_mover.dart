import 'package:alma/app/constants/log_narratives.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_home_move.dart';
import 'package:alma/core/engine/store/store_logger.dart';
import 'package:alma/core/engine/store/store_sale.dart';
import 'package:alma/core/engine/store/store_valuation.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/owned_store_item.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// Plans and carries out a change of home, with what happens to the home objects.
class StoreHomeMover {
  const StoreHomeMover(this._catalogue, this._valuation, this._money);

  final StoreCatalogue _catalogue;
  final StoreValuation _valuation;
  final MoneyFormatter _money;

  /// Plans moving to [newHome], or back to the family home without one.
  /// [year] sets how old everything is when it is sold.
  StoreHomeMove plan(LifeState state, StoreItem? newHome, int year) {
    final StoreHoldings holdings = _catalogue.holdingsOf(state.storeState);
    final List<StoreHolding> kept = [];
    final List<StoreSale> sold = [];
    int freeSpaces = newHome?.spaces ?? 0;
    for (final StoreHolding holding in holdings.homeObjects) {
      final StoreItem item = holding.item;
      // Without a home nothing stays, whatever its size.
      final bool fits =
          newHome != null &&
          item.acceptsHome(newHome) &&
          item.spacesNeeded <= freeSpaces;
      if (fits) {
        freeSpaces -= item.spacesNeeded;
        kept.add(holding);
      } else {
        sold.add(
          StoreSale(
            holding: holding,
            amount: _valuation.sellValue(holding, year),
          ),
        );
      }
    }
    final StoreHolding? oldHome = holdings.home;
    return StoreHomeMove(
      newHome: newHome,
      oldHome: oldHome,
      oldHomeAmount: oldHome == null ? 0 : _valuation.sellValue(oldHome, year),
      kept: kept,
      sold: sold,
    );
  }

  /// Changes the home, the objects and the money. Writes nothing in the log.
  LifeState apply(LifeState state, StoreHomeMove move) {
    final StoreItem? newHome = move.newHome;
    final Set<String> soldIds = move.sold
        .map((StoreSale sale) => sale.holding.item.id)
        .toSet();
    return state
        .copyWith(money: state.money + move.moneyChange)
        .withStoreState(
          state.storeState
              .withoutItems(soldIds)
              .copyWith(
                home: newHome == null
                    ? null
                    : OwnedStoreItem(
                        itemId: newHome.id,
                        pricePaid: newHome.price,
                        boughtYear: state.currentYear,
                      ),
              ),
        );
  }

  /// Goes back to the family home. [leavingMessage] says how the home was left.
  LifeState leave(LifeState state, StoreHomeMove move, String leavingMessage) {
    state = StoreLogger.log(apply(state, move), leavingMessage);
    if (move.sold.isNotEmpty) {
      state = StoreLogger.log(
        state,
        LogNarratives.storeObjectsSoldWithHome(
          _money.format(move.soldObjectsAmount),
          soldNames(move),
        ),
      );
    }
    return StoreLogger.log(state, LogNarratives.storeBackToFamilyHome);
  }

  List<String> soldNames(StoreHomeMove move) => move.sold
      .map((StoreSale sale) => sale.holding.item.nameInSentence)
      .toList();
}
