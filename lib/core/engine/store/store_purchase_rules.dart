import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';
import 'package:alma/core/engine/store/store_home_move.dart';
import 'package:alma/core/engine/store/store_home_mover.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// Decides whether a life can buy an item.
class StorePurchaseRules {
  const StorePurchaseRules(this._catalogue, this._mover);

  final StoreCatalogue _catalogue;
  final StoreHomeMover _mover;

  /// The first reason that applies, or null when the item can be bought.
  StoreBlock? blockFor(LifeState state, StoreItem item) {
    final StoreHoldings holdings = _catalogue.holdingsOf(state.storeState);
    if (holdings.byId(item.id) != null) return StoreBlock(_ownedReason(item));
    if (!_catalogue.isUnlockedAt(item, state.age)) {
      return const StoreBlock(StoreBlockReason.lifeStage);
    }
    if (!item.acceptsHome(holdings.home?.item)) {
      return const StoreBlock(StoreBlockReason.homeKind);
    }
    if (item.spacesNeeded > holdings.freeSpaces) {
      return StoreBlock(
        holdings.totalSpaces == 0
            ? StoreBlockReason.homeWithSpaces
            : StoreBlockReason.moreSpaces,
        freeSpaces: holdings.freeSpaces,
      );
    }
    return _moneyBlock(state, item);
  }

  StoreBlockReason _ownedReason(StoreItem item) {
    if (item.isHome) return StoreBlockReason.livingHere;
    if (item.isMembership) return StoreBlockReason.membershipActive;
    return StoreBlockReason.owned;
  }

  StoreBlock? _moneyBlock(LifeState state, StoreItem item) {
    final StoreHomeMove? move = item.isHome
        ? _mover.plan(state, item, state.currentYear)
        : null;
    // The first year of a rent or a membership has to be in hand, although it
    // is charged at the end of the year.
    final bool coversFirstYear = item.isRentedHome || item.isMembership;
    final int needed = coversFirstYear ? item.yearlyCost : item.price;
    final int missing = needed - state.money - (move?.salesAmount ?? 0);
    if (needed == 0 || missing <= 0) return null;
    final StoreBlockReason reason;
    if (coversFirstYear) {
      reason = StoreBlockReason.moneyFirstYear;
    } else if (move?.oldHome?.item.isOwnedHome ?? false) {
      reason = StoreBlockReason.moneyAfterSale;
    } else {
      reason = StoreBlockReason.money;
    }
    return StoreBlock(reason, missingMoney: missing);
  }
}
