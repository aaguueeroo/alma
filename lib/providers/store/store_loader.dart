import 'package:flutter_riverpod/legacy.dart';
import 'package:alma/app/utils/error_logger.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/data/seed/seed_loader.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/store/store_load_status.dart';

/// Loads the store's catalogue and the currency for the country of a life.
class StoreLoader extends StateNotifier<StoreLoadStatus> {
  StoreLoader({
    required this.seedLoader,
    required this.storeEngine,
    required this.money,
  }) : super(StoreLoadStatus.loading);

  final SeedLoader seedLoader;
  final StoreEngine storeEngine;
  final MoneyFormatter money;

  /// Never throws: a life can be played without the store.
  Future<void> load(String templateId) async {
    state = StoreLoadStatus.loading;
    money.loadSymbol(kDefaultCurrencySymbol);
    storeEngine.clearCatalogue();
    try {
      final StoreCountryConfig country = await seedLoader
          .loadStoreCountryConfig(await _countryOf(templateId));
      money.loadSymbol(country.currencySymbol);
      storeEngine.loadCatalogue(
        StoreCatalogue(
          items: await seedLoader.loadStoreItems(),
          settings: await seedLoader.loadStoreSettings(),
          country: country,
        ),
      );
      state = StoreLoadStatus.ready;
    } catch (e, stackTrace) {
      ErrorLogger.logError(e, stackTrace, 'loadStore');
      state = StoreLoadStatus.error;
    }
  }

  Future<String> _countryOf(String templateId) async {
    final List<LifeTemplate> templates = await seedLoader.loadLifeTemplates();
    return templates
            .where((LifeTemplate template) => template.id == templateId)
            .firstOrNull
            ?.country ??
        'default';
  }
}

final storeLoaderProvider = StateNotifierProvider<StoreLoader, StoreLoadStatus>(
  (ref) {
    return StoreLoader(
      seedLoader: ref.watch(seedLoaderProvider),
      storeEngine: ref.watch(storeEngineProvider),
      money: ref.watch(moneyFormatterProvider),
    );
  },
);
