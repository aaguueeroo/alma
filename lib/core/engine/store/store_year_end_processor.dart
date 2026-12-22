import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/constants/log_narratives.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_effects_calculator.dart';
import 'package:alma/core/engine/store/store_home_mover.dart';
import 'package:alma/core/engine/store/store_logger.dart';
import 'package:alma/core/engine/store/store_valuation.dart';
import 'package:alma/core/models/game_log.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// The end of a year for what a life owns: the yearly costs are paid and the
/// effects count. Once the other engines have used them, things wear out.
class StoreYearEndProcessor {
  const StoreYearEndProcessor(
    this._catalogue,
    this._valuation,
    this._mover,
    this._effects,
    this._money,
  );

  final StoreCatalogue _catalogue;
  final StoreValuation _valuation;
  final StoreHomeMover _mover;
  final StoreEffectsCalculator _effects;
  final MoneyFormatter _money;

  LifeState process(LifeState state) => _applyEffects(_payYearlyCosts(state));

  StoreHoldings _holdings(LifeState state) =>
      _catalogue.holdingsOf(state.storeState);

  /// The year that ends has been lived in full, so things are a year older.
  int _yearAfter(LifeState state) => state.currentYear + 1;

  /// Removes what has no years left. For the new year, once it has started, so
  /// the last year of an object counts in full.
  LifeState wearOut(LifeState state) {
    final List<StoreHolding> worn = _holdings(state).items
        .where((StoreHolding h) => h.yearsLeft(state.currentYear) == 0)
        .toList();
    if (worn.isEmpty) return state;
    state = state.withStoreState(
      state.storeState.withoutItems(
        worn.map((StoreHolding h) => h.item.id).toSet(),
      ),
    );
    for (final StoreHolding holding in worn) {
      state = StoreLogger.log(
        state,
        LogNarratives.storeWoreOut(
          holding.item.nameInSentence,
          holding.item.lastsYears!,
        ),
      );
    }
    return state;
  }

  LifeState _payYearlyCosts(LifeState state) {
    final List<StoreHolding> withCost = _holdings(
      state,
    ).all.where((StoreHolding h) => h.item.yearlyCost > 0).toList();
    final List<GameLog> logsBefore = state.logs;
    int paid = 0;
    for (final StoreHolding holding in withCost) {
      // It may have been sold with the home.
      if (_holdings(state).byId(holding.item.id) == null) continue;
      final int cost = holding.item.yearlyCost;
      if (state.money >= cost) {
        state = state.copyWith(money: state.money - cost);
        paid += cost;
      } else {
        state = _lose(state, holding);
      }
    }
    if (paid == 0) return state;
    // What was paid is only known now, but the log tells it before the losses.
    final List<GameLog> losses = state.logs.skip(logsBefore.length).toList();
    state = StoreLogger.log(
      state.copyWith(logs: logsBefore),
      LogNarratives.storeYearlyCostsPaid(_money.format(paid)),
    );
    return state.copyWith(logs: [...state.logs, ...losses]);
  }

  LifeState _lose(LifeState state, StoreHolding holding) {
    final StoreItem item = holding.item;
    final int amount = _valuation.sellValue(holding, _yearAfter(state));
    if (item.isHome) {
      return _mover.leave(
        state,
        _mover.plan(state, null, _yearAfter(state)),
        item.isRentedHome
            ? LogNarratives.storeLostRentedHome(item.nameInSentence)
            : LogNarratives.storeLostOwnedHome(
                item.nameInSentence,
                _money.format(amount),
              ),
      );
    }
    return StoreLogger.log(
      state
          .copyWith(money: state.money + amount)
          .withStoreState(state.storeState.withoutItems({item.id})),
      item.isMembership
          ? LogNarratives.storeLostMembership(item.nameInSentence)
          : LogNarratives.storeLostObject(
              item.nameInSentence,
              _money.format(amount),
            ),
    );
  }

  /// Applies the health effects and logs everything that counted this year. The
  /// work, study, free days and slower decline totals are read by their engines.
  LifeState _applyEffects(LifeState state) {
    final StoreHoldings holdings = _holdings(state);
    if (holdings.isEmpty) return state;
    final Map<StoreEffectType, double> totals = {
      for (final StoreEffectType type in StoreEffectType.values)
        type: _effects.total(holdings, type, state.age),
    };
    final List<String> counted = totals.entries
        .where(
          (MapEntry<StoreEffectType, double> e) =>
              e.value != 0 && _counts(state, e.key, e.value),
        )
        .map(
          (MapEntry<StoreEffectType, double> e) =>
              LogNarratives.storeEffect(e.key, e.value),
        )
        .toList();
    final HealthState? health = state.healthState;
    if (health != null) {
      state = state.copyWith(
        healthState: health.copyWith(
          physicalHealth: _add(
            health.physicalHealth,
            totals[StoreEffectType.physical]!,
          ),
          mentalHealth: _add(
            health.mentalHealth,
            totals[StoreEffectType.mental]!,
          ),
          stress: _add(health.stress, totals[StoreEffectType.stress]!),
        ),
      );
    }
    return StoreLogger.log(
      state,
      counted.isEmpty
          ? LogNarratives.storeNoYearlyEffects
          : LogNarratives.storeYearlyEffects(counted),
    );
  }

  /// Whether a total changes anything in this life this year.
  bool _counts(LifeState state, StoreEffectType type, double value) {
    final HealthState? health = state.healthState;
    bool moves(double? current) =>
        current != null && _add(current, value) != current;
    return switch (type) {
      StoreEffectType.workPerformance =>
        state.workState?.currentEmployments.isNotEmpty ?? false,
      StoreEffectType.studyPerformance =>
        state.educationState?.currentEnrollment?.isActive ?? false,
      StoreEffectType.freeDays => true,
      StoreEffectType.physical => moves(health?.physicalHealth),
      StoreEffectType.mental => moves(health?.mentalHealth),
      StoreEffectType.stress => moves(health?.stress),
      // Health has no natural decline in the first year of a life.
      StoreEffectType.slowerDecline => health != null && state.age > 0,
    };
  }

  double _add(double current, double change) =>
      (current + change).clamp(0.0, kMaxHealthValue.toDouble());
}
