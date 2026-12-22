import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/constants/log_narratives.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_effects_calculator.dart';
import 'package:alma/core/engine/store/store_home_mover.dart';
import 'package:alma/core/engine/store/store_logger.dart';
import 'package:alma/core/engine/store/store_valuation.dart';
import 'package:alma/core/engine/store/store_year_end.dart';
import 'package:alma/core/models/game_log.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// The end of a year for what a life owns, around the other engines' year end:
/// the yearly costs are paid and the effects count, then part of the health
/// lost is given back, and once the new year has started things wear out.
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

  StoreYearEnd start(LifeState state) => _applyEffects(_payYearlyCosts(state));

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

  /// Applies the health effects and notes everything that counts this year. The
  /// work, study and free days totals are read by their engines.
  StoreYearEnd _applyEffects(LifeState state) {
    final StoreHoldings holdings = _holdings(state);
    final Map<StoreEffectType, double> totals = {
      for (final StoreEffectType type in StoreEffectType.values)
        type: _effects.total(holdings, type, state.age),
    };
    final Map<StoreEffectType, double> counted = {
      for (final MapEntry<StoreEffectType, double> e in totals.entries)
        if (e.value != 0 && _counts(state, e.key, e.value)) e.key: e.value,
    };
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
    return StoreYearEnd(state: state, counted: counted);
  }

  LifeState finish(
    LifeState state,
    StoreYearEnd yearEnd,
    HealthState? healthBefore,
  ) {
    final StoreHoldings holdings = _holdings(state);
    if (holdings.isEmpty) return state;
    final double slower = _effects.total(
      holdings,
      StoreEffectType.slowerDecline,
      state.age,
    );
    final HealthState? health = state.healthState;
    final HealthState? eased = _giveBack(healthBefore, health, slower);
    final Map<StoreEffectType, double> counted = {
      ...yearEnd.counted,
      if (eased != health) StoreEffectType.slowerDecline: slower,
    };
    return StoreLogger.log(
      state.copyWith(healthState: eased),
      counted.isEmpty
          ? LogNarratives.storeNoYearlyEffects
          : LogNarratives.storeYearlyEffects([
              for (final MapEntry<StoreEffectType, double> e in counted.entries)
                LogNarratives.storeEffect(e.key, e.value),
            ]),
    );
  }

  /// [after] with [percent] of each loss since [before] given back.
  HealthState? _giveBack(
    HealthState? before,
    HealthState? after,
    double percent,
  ) {
    if (before == null || after == null) return after;
    double eased(double from, double to) =>
        to + max(0, from - to) * percent / 100;
    return after.copyWith(
      physicalHealth: eased(before.physicalHealth, after.physicalHealth),
      mentalHealth: eased(before.mentalHealth, after.mentalHealth),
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
      // Only known once the health engine has ended its year.
      StoreEffectType.slowerDecline => false,
    };
  }

  double _add(double current, double change) =>
      (current + change).clamp(0.0, kMaxHealthValue.toDouble());
}
