import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/store/store_effect.dart';
import 'package:alma/core/models/store/store_item_kind.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/core/models/store/store_unlock.dart';

part 'store_item.freezed.dart';
part 'store_item.g.dart';

@freezed
sealed class StoreItem with _$StoreItem {
  const StoreItem._();

  const factory StoreItem({
    required String id,
    required String name,
    required String nameWithArticle,
    required String description,
    required StoreShelf shelf,
    required StoreItemKind kind,
    @Default(StoreUnlock()) StoreUnlock unlock,
    @Default(0) int price,
    @Default(0) int yearlyCost,
    int? lastsYears,

    /// Homes: how many spaces they have for home objects.
    @Default(0) int spaces,

    /// Homes: the kinds of home they count as.
    @Default([]) List<String> homeKinds,

    /// Home objects: how many spaces they take up.
    @Default(0) int spacesNeeded,

    /// Home objects: the kind of home they need.
    String? requiredHomeKind,
    @Default([]) List<StoreEffect> effects,
  }) = _StoreItem;

  bool get isRentedHome => kind == StoreItemKind.rentedHome;

  bool get isOwnedHome => kind == StoreItemKind.ownedHome;

  bool get isHome => isRentedHome || isOwnedHome;

  bool get isMembership => kind == StoreItemKind.membership;

  bool get isHomeObject => spacesNeeded > 0 || requiredHomeKind != null;

  /// The name in the middle of a sentence, as in "your laptop".
  String get nameInSentence => name.toLowerCase();

  bool acceptsHome(StoreItem? home) =>
      requiredHomeKind == null ||
      (home?.homeKinds.contains(requiredHomeKind) ?? false);

  factory StoreItem.fromJson(Map<String, dynamic> json) =>
      _$StoreItemFromJson(json);
}
