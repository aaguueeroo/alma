import 'package:alma/core/models/store/owned_store_item.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_home_kind.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_settings.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/core/models/store/store_state.dart';

/// Everything the store sells and its rules' numbers, for the country of a life.
class StoreCatalogue {
  StoreCatalogue({
    required this.items,
    required this.settings,
    required this.country,
  }) : _itemsById = {for (final StoreItem item in items) item.id: item};

  final List<StoreItem> items;
  final StoreSettings settings;
  final StoreCountryConfig country;
  final Map<String, StoreItem> _itemsById;

  StoreItem? itemById(String id) => _itemsById[id];

  List<StoreItem> itemsOnShelf(StoreShelf shelf) =>
      items.where((StoreItem item) => item.shelf == shelf).toList();

  bool isUnlockedAt(StoreItem item, int age) =>
      age >= (settings.lifeStages[item.unlock.lifeStage] ?? 0);

  /// The first shelf with something the age has unlocked.
  StoreShelf openingShelf(int age) => StoreShelf.values.firstWhere(
    (StoreShelf shelf) =>
        itemsOnShelf(shelf).any((StoreItem item) => isUnlockedAt(item, age)),
    orElse: () => StoreShelf.values.first,
  );

  /// The name of a kind of home with its article ("a house").
  String homeKindName(String kindId) =>
      settings.homeKinds
          .where((StoreHomeKind kind) => kind.id == kindId)
          .firstOrNull
          ?.nameWithArticle ??
      kindId;

  /// Owned things that a mod took out of the catalogue are left out.
  StoreHoldings holdingsOf(StoreState state) {
    final OwnedStoreItem? home = state.home;
    return StoreHoldings(
      home: home == null ? null : _holdingOf(home),
      items: state.items.map(_holdingOf).nonNulls.toList(),
    );
  }

  StoreHolding? _holdingOf(OwnedStoreItem owned) {
    final StoreItem? item = itemById(owned.itemId);
    return item == null ? null : StoreHolding(owned: owned, item: item);
  }
}
