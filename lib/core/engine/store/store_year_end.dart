import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_effect_type.dart';

/// A year end of the store that is under way: the life after its first half,
/// and the effects that have counted so far, for the line that sums them up.
class StoreYearEnd {
  const StoreYearEnd({required this.state, this.counted = const {}});

  final LifeState state;
  final Map<StoreEffectType, double> counted;
}
