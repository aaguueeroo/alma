import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/ui/life/store/store_texts.dart';

/// What the store's screens show while the store is open.
class StoreView {
  const StoreView({
    required this.life,
    required this.engine,
    required this.catalogue,
    required this.holdings,
    required this.texts,
  });

  final LifeState life;
  final StoreEngine engine;
  final StoreCatalogue catalogue;
  final StoreHoldings holdings;
  final StoreTexts texts;
}
