import 'dart:math';

import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_effect.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';

/// Adds up the effects of everything owned, within the caps.
class StoreEffectsCalculator {
  const StoreEffectsCalculator(this._catalogue);

  final StoreCatalogue _catalogue;

  double total(StoreHoldings holdings, StoreEffectType type, int age) {
    double sum = 0;
    final Map<String, double> strongestByGroup = {};
    for (final StoreHolding holding in holdings.all) {
      for (final StoreEffect effect in holding.item.effects) {
        if (effect.type != type || effect.isExpiredAt(age)) continue;
        final String? group = effect.exclusiveGroup;
        if (group == null) {
          sum += effect.value;
        } else {
          strongestByGroup[group] = max(
            strongestByGroup[group] ?? effect.value,
            effect.value,
          );
        }
      }
    }
    sum = strongestByGroup.values.fold(sum, (double a, double b) => a + b);
    final double? cap = _catalogue.settings.effectCaps[type];
    return cap == null ? sum : sum.clamp(-cap, cap);
  }

  /// Another owned item whose [type] effect doesn't add up with the one of [item].
  StoreItem? rivalOf(
    StoreHoldings holdings,
    StoreItem item,
    StoreEffectType type,
  ) {
    final Set<String> groups = _groupsOf(item, type);
    return holdings.all
        .map((StoreHolding holding) => holding.item)
        .where((StoreItem other) => other.id != item.id)
        .where(
          (StoreItem other) =>
              _groupsOf(other, type).intersection(groups).isNotEmpty,
        )
        .firstOrNull;
  }

  Set<String> _groupsOf(StoreItem item, StoreEffectType type) => item.effects
      .where((StoreEffect effect) => effect.type == type)
      .map((StoreEffect effect) => effect.exclusiveGroup)
      .nonNulls
      .toSet();
}
