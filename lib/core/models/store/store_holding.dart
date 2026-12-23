import 'package:alma/core/models/store/owned_store_item.dart';
import 'package:alma/core/models/store/store_item.dart';

/// Something the life owns, together with its entry in the catalogue.
class StoreHolding {
  const StoreHolding({required this.owned, required this.item});

  final OwnedStoreItem owned;
  final StoreItem item;

  /// Null when it doesn't wear out.
  int? yearsLeft(int year) {
    final int? lastsYears = item.lastsYears;
    if (lastsYears == null) return null;
    return (lastsYears - owned.yearsOwned(year)).clamp(0, lastsYears);
  }
}
