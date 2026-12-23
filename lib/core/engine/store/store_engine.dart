import 'package:alma/app/constants/log_narratives.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_action_result.dart';
import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/engine/store/store_closed_reason.dart';
import 'package:alma/core/engine/store/store_effects_calculator.dart';
import 'package:alma/core/engine/store/store_home_move.dart';
import 'package:alma/core/engine/store/store_home_mover.dart';
import 'package:alma/core/engine/store/store_logger.dart';
import 'package:alma/core/engine/store/store_purchase_rules.dart';
import 'package:alma/core/engine/store/store_valuation.dart';
import 'package:alma/core/engine/store/store_year_end.dart';
import 'package:alma/core/engine/store/store_year_end_processor.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/owned_store_item.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// The store of the life being played: what can be bought, what is owned and
/// what it changes. Before a catalogue is loaded it changes nothing.
class StoreEngine {
  StoreEngine({MoneyFormatter? money}) : _money = money ?? MoneyFormatter();

  final MoneyFormatter _money;
  StoreCatalogue? _catalogue;
  late StoreValuation _valuation;
  late StoreHomeMover _mover;
  late StorePurchaseRules _rules;
  late StoreEffectsCalculator _effects;
  late StoreYearEndProcessor _yearEnd;

  void loadCatalogue(StoreCatalogue catalogue) {
    _valuation = StoreValuation(catalogue);
    _mover = StoreHomeMover(catalogue, _valuation, _money);
    _rules = StorePurchaseRules(catalogue, _mover);
    _effects = StoreEffectsCalculator(catalogue);
    _yearEnd = StoreYearEndProcessor(
      catalogue,
      _valuation,
      _mover,
      _effects,
      _money,
    );
    _catalogue = catalogue;
  }

  void clearCatalogue() => _catalogue = null;

  /// Null until it is loaded.
  StoreCatalogue? get catalogue => _catalogue;

  StoreHoldings holdings(LifeState state) =>
      _catalogue?.holdingsOf(state.storeState) ?? const StoreHoldings();

  /// Null when the store is open.
  StoreClosedReason? closedReason(LifeState state) {
    if (state.isDead) return StoreClosedReason.death;
    if (state.pendingEvent != null) return StoreClosedReason.event;
    return null;
  }

  StoreBlock? blockFor(LifeState state, StoreItem item) =>
      _rules.blockFor(state, item);

  /// Plans moving to [newHome], or back to the family home without one.
  StoreHomeMove planMove(LifeState state, StoreItem? newHome) =>
      _mover.plan(state, newHome, state.currentYear);

  int sellValue(LifeState state, StoreHolding holding) =>
      _valuation.sellValue(holding, state.currentYear);

  /// See [StoreEffectsCalculator.rivalOf].
  StoreItem? slowerDeclineRival(LifeState state, StoreItem item) =>
      _effects.rivalOf(holdings(state), item, StoreEffectType.slowerDecline);

  /// Null when the item can't be bought.
  StoreActionResult? buy(LifeState state, StoreItem item) {
    if (_catalogue == null || closedReason(state) != null) return null;
    if (blockFor(state, item) != null) return null;
    return item.isHome ? _takeHome(state, item) : _buyThing(state, item);
  }

  /// Sells an object, cancels a membership or leaves a home. Null when
  /// [itemId] isn't owned.
  StoreActionResult? letGo(LifeState state, String itemId) {
    if (_catalogue == null || closedReason(state) != null) return null;
    final StoreHolding? holding = holdings(state).byId(itemId);
    if (holding == null) return null;
    final StoreItem item = holding.item;
    final int amount = sellValue(state, holding);
    final String message = _leavingMessage(item, amount);
    final LifeState newState = item.isHome
        ? _mover.leave(state, planMove(state, null), message)
        : StoreLogger.log(
            state
                .copyWith(money: state.money + amount)
                .withStoreState(state.storeState.withoutItems({itemId})),
            message,
          );
    return StoreActionResult(state: newState, message: message);
  }

  /// Pays the yearly costs and applies the effects. Runs before the other
  /// engines end their year.
  StoreYearEnd startYearEnd(LifeState state) =>
      _catalogue == null ? StoreYearEnd(state: state) : _yearEnd.start(state);

  /// Gives back a share of the health lost since [healthBefore] and logs what
  /// the things owned did. Runs right after the health engine ends its year.
  LifeState finishYearEnd(
    LifeState state,
    StoreYearEnd yearEnd,
    HealthState? healthBefore,
  ) => _catalogue == null
      ? state
      : _yearEnd.finish(state, yearEnd, healthBefore);

  /// Breaks what has reached its years. Runs once the new year has started.
  LifeState wearOut(LifeState state) =>
      _catalogue == null ? state : _yearEnd.wearOut(state);

  int workPerformanceBonus(LifeState state) =>
      _total(state, StoreEffectType.workPerformance).round();

  int studyPerformanceBonus(LifeState state) =>
      _total(state, StoreEffectType.studyPerformance).round();

  int extraFreeDays(LifeState state) =>
      _total(state, StoreEffectType.freeDays).round();

  double _total(LifeState state, StoreEffectType type) =>
      _catalogue == null ? 0 : _effects.total(holdings(state), type, state.age);

  StoreActionResult _buyThing(LifeState state, StoreItem item) {
    final String message = item.isMembership
        ? LogNarratives.storeSignedUp(item.nameWithArticle)
        : LogNarratives.storeBought(
            item.nameWithArticle,
            _money.format(item.price),
          );
    final OwnedStoreItem owned = OwnedStoreItem(
      itemId: item.id,
      pricePaid: item.price,
      boughtYear: state.currentYear,
    );
    final LifeState newState = state
        .copyWith(money: state.money - item.price)
        .withStoreState(
          state.storeState.copyWith(items: [...state.storeState.items, owned]),
        );
    return StoreActionResult(
      state: StoreLogger.log(newState, message),
      message: message,
    );
  }

  StoreActionResult _takeHome(LifeState state, StoreItem home) {
    final StoreHomeMove move = planMove(state, home);
    LifeState newState = _mover.apply(state, move);
    final StoreItem? oldHome = move.oldHome?.item;
    if (oldHome != null) {
      newState = StoreLogger.log(
        newState,
        _leavingMessage(oldHome, move.oldHomeAmount),
      );
    }
    if (move.sold.isNotEmpty) {
      newState = StoreLogger.log(
        newState,
        LogNarratives.storeObjectsDidNotFit(
          _money.format(move.soldObjectsAmount),
          _mover.soldNames(move),
        ),
      );
    }
    final String message = home.isRentedHome
        ? LogNarratives.storeRentedHome(
            home.nameWithArticle,
            _money.format(home.yearlyCost),
          )
        : LogNarratives.storeBoughtHome(
            home.nameWithArticle,
            _money.format(home.price),
          );
    return StoreActionResult(
      state: StoreLogger.log(newState, message),
      message: message,
    );
  }

  String _leavingMessage(StoreItem item, int amount) {
    if (item.isRentedHome) {
      return LogNarratives.storeLeftHome(item.nameInSentence);
    }
    if (item.isMembership) {
      return LogNarratives.storeCancelled(item.nameInSentence);
    }
    return LogNarratives.storeSold(item.nameInSentence, _money.format(amount));
  }
}
