import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_state.dart';

const String _kStoreKey = 'store';

/// The store's typed state inside [LifeState.lifeData].
extension LifeStoreState on LifeState {
  StoreState get storeState {
    final Object? json = lifeData[_kStoreKey];
    if (json is! Map) return const StoreState();
    return StoreState.fromJson(Map<String, dynamic>.from(json));
  }

  LifeState withStoreState(StoreState storeState) =>
      copyWith(lifeData: {...lifeData, _kStoreKey: storeState.toJson()});
}
