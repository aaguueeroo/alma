import 'package:alma/core/models/store/store_holding.dart';

/// A home object that is sold with a move, and for how much.
class StoreSale {
  const StoreSale({required this.holding, required this.amount});

  final StoreHolding holding;
  final int amount;
}
