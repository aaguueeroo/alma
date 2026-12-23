import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/store/owned_store_item.dart';

part 'store_state.freezed.dart';
part 'store_state.g.dart';

/// What a life owns from the store. Without a [home] it lives in the family home.
@freezed
sealed class StoreState with _$StoreState {
  const StoreState._();

  // The in-memory JSON must be plain maps, because it lives in LifeState.lifeData.
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory StoreState({
    OwnedStoreItem? home,

    /// Objects and memberships, in the order they were bought.
    @Default([]) List<OwnedStoreItem> items,
  }) = _StoreState;

  StoreState withoutItems(Set<String> itemIds) => copyWith(
    items: items
        .where((OwnedStoreItem owned) => !itemIds.contains(owned.itemId))
        .toList(),
  );

  factory StoreState.fromJson(Map<String, dynamic> json) =>
      _$StoreStateFromJson(json);
}
