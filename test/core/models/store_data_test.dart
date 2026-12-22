import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/life_stage.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/core/models/store/store_home_kind.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_settings.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/core/models/store/store_state.dart';
import 'package:alma/data/seed/seed_loader.dart';

import '../../helpers/store_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('what is owned survives saving and loading the life', () {
    final LifeState state = testLife(home: house, owned: [laptop, gym]);
    final LifeState loaded = LifeState.fromJson(
      jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
    );
    expect(loaded.storeState, state.storeState);
    expect(loaded.storeState.items, hasLength(2));
  });

  test('a life saved before the store opens with nothing owned', () {
    final LifeState state = testLife().copyWith(lifeData: {'name': 'Ana'});
    expect(state.storeState, const StoreState());
    expect(state.withStoreState(const StoreState()).lifeData['name'], 'Ana');
  });

  test('what a mod took out of the catalogue is ignored', () {
    final StoreItem gone = testItem('gone', yearlyCost: 10);
    final LifeState state = endStoreYear(
      testStoreEngine(),
      testLife(money: 100, owned: [gone]),
    );
    expect(state.money, 100);
    expect(ownedIdsOf(state), ['gone']);
  });

  test('the catalogue in the assets is complete', () async {
    final SeedLoader loader = SeedLoader();
    final List<StoreItem> items = await loader.loadStoreItems();
    final StoreSettings settings = await loader.loadStoreSettings();
    final Set<String> kinds = settings.homeKinds
        .map((StoreHomeKind kind) => kind.id)
        .toSet();
    expect(
      items.map((StoreItem item) => item.id).toSet(),
      hasLength(items.length),
    );
    expect(
      items.map((StoreItem item) => item.shelf).toSet(),
      StoreShelf.values.toSet(),
    );
    expect(settings.lifeStages.keys, LifeStage.values);
    for (final StoreItem item in items) {
      expect(kinds, containsAll([...item.homeKinds, ?item.requiredHomeKind]));
    }
  });

  test('each country has its currency, and the rest use dollars', () async {
    final SeedLoader loader = SeedLoader();
    Future<String> amountIn(String country) async {
      final StoreCountryConfig config = await loader.loadStoreCountryConfig(
        country,
      );
      final MoneyFormatter money = MoneyFormatter()
        ..loadSymbol(config.currencySymbol);
      return money.format(1234567);
    }

    expect(await amountIn('Japan'), '¥1,234,567');
    expect(await amountIn('Brazil'), r'R$1,234,567');
    expect(await amountIn('UK'), '£1,234,567');
    expect(await amountIn('Spain'), r'$1,234,567');
  });
}
