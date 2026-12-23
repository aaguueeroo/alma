import 'dart:math';

import 'package:alma/core/models/store/store_holding.dart';

/// Everything the life owns that is still in the catalogue.
class StoreHoldings {
  const StoreHoldings({this.home, this.items = const []});

  final StoreHolding? home;

  /// Objects and memberships, in the order they were bought.
  final List<StoreHolding> items;

  /// The home first, then the rest in the order bought.
  List<StoreHolding> get all => [?home, ...items];

  bool get isEmpty => home == null && items.isEmpty;

  List<StoreHolding> get objects =>
      items.where((StoreHolding h) => !h.item.isMembership).toList();

  List<StoreHolding> get memberships =>
      items.where((StoreHolding h) => h.item.isMembership).toList();

  List<StoreHolding> get homeObjects =>
      items.where((StoreHolding h) => h.item.isHomeObject).toList();

  int get totalSpaces => home?.item.spaces ?? 0;

  int get usedSpaces =>
      items.fold(0, (int sum, StoreHolding h) => sum + h.item.spacesNeeded);

  int get freeSpaces => max(0, totalSpaces - usedSpaces);

  int get yearlyCost =>
      all.fold(0, (int sum, StoreHolding h) => sum + h.item.yearlyCost);

  StoreHolding? byId(String itemId) =>
      all.where((StoreHolding h) => h.item.id == itemId).firstOrNull;
}
