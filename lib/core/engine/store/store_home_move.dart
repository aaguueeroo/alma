import 'package:alma/core/engine/store/store_sale.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_item.dart';

/// What happens when a life changes home. Without a [newHome] it goes back to
/// the family home.
class StoreHomeMove {
  const StoreHomeMove({
    required this.newHome,
    required this.oldHome,
    required this.oldHomeAmount,
    required this.kept,
    required this.sold,
  });

  final StoreItem? newHome;
  final StoreHolding? oldHome;

  /// What the old home is sold for. Zero for a rented one.
  final int oldHomeAmount;
  final List<StoreHolding> kept;
  final List<StoreSale> sold;

  int get soldObjectsAmount =>
      sold.fold(0, (int sum, StoreSale sale) => sum + sale.amount);

  int get salesAmount => oldHomeAmount + soldObjectsAmount;

  int get moneyChange => salesAmount - (newHome?.price ?? 0);
}
