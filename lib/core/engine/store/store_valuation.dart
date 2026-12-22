import 'dart:math';

import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/core/models/store/store_holding.dart';

/// What the things a life owns can be sold for.
class StoreValuation {
  const StoreValuation(this._catalogue);

  final StoreCatalogue _catalogue;

  int sellValue(StoreHolding holding, int year) {
    if (holding.item.isMembership || holding.item.isRentedHome) return 0;
    return holding.item.isOwnedHome
        ? _homeValue(holding, year)
        : _objectValue(holding, year);
  }

  int _homeValue(StoreHolding holding, int year) {
    final StoreCountryConfig country = _catalogue.country;
    final num share = max(
      pow(1 + country.homeYearlyRate, holding.owned.yearsOwned(year)),
      country.homeMinValueShare,
    );
    final double afterCost = 1 - _catalogue.settings.homeSellingCostShare;
    return (holding.owned.pricePaid * share * afterCost).round();
  }

  int _objectValue(StoreHolding holding, int year) {
    final int? yearsLeft = holding.yearsLeft(year);
    final double lifeLeft = yearsLeft == null
        ? 1
        : yearsLeft / holding.item.lastsYears!;
    return (holding.owned.pricePaid *
            _catalogue.settings.objectResaleShare *
            lifeLeft)
        .round();
  }
}
