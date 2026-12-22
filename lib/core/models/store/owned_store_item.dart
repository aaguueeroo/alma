import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'owned_store_item.freezed.dart';
part 'owned_store_item.g.dart';

@freezed
sealed class OwnedStoreItem with _$OwnedStoreItem {
  const OwnedStoreItem._();

  const factory OwnedStoreItem({
    required String itemId,
    @Default(0) int pricePaid,
    required int boughtYear,
  }) = _OwnedStoreItem;

  /// Full years owned by the start of [year].
  int yearsOwned(int year) => max(0, year - boughtYear);

  factory OwnedStoreItem.fromJson(Map<String, dynamic> json) =>
      _$OwnedStoreItemFromJson(json);
}
