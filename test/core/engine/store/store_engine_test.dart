import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';
import 'package:alma/core/engine/store/store_closed_reason.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/engine/store/store_home_move.dart';
import 'package:alma/core/engine/store/store_sale.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_item.dart';

import '../../../helpers/store_fixtures.dart';

void main() {
  late StoreEngine engine;

  setUp(() => engine = testStoreEngine());

  LifeState buy(LifeState state, StoreItem item) =>
      engine.buy(state, item)!.state;

  int sellValue(LifeState state, StoreItem item, {StoreEngine? inEngine}) {
    final StoreEngine store = inEngine ?? engine;
    return store.sellValue(state, store.holdings(state).byId(item.id)!);
  }

  group('buying', () {
    test('an object takes its price at once and is logged', () {
      final LifeState before = testLife(money: 2000);
      final LifeState after = buy(before, laptop);
      expect(after.money, 500);
      expect(after.timeRemaining, before.timeRemaining);
      expect(ownedIdsOf(after), ['laptop']);
      expect(storeLogsOf(after), [r'You bought a laptop for $1,500.']);
    });

    test('a rent or a membership charges nothing until the year ends', () {
      LifeState state = buy(testLife(money: 1600), room);
      state = buy(state, gym);
      expect(state.money, 1600);
      expect(storeLogsOf(state), [
        r'You moved into a room. The rent is $1,000 a year.',
        'You signed up for a gym.',
      ]);
    });

    test('says the first reason that applies, in order', () {
      void expectBlock(
        LifeState state,
        StoreItem item,
        StoreBlockReason reason,
      ) {
        expect(engine.blockFor(state, item)?.reason, reason, reason: item.id);
        expect(engine.buy(state, item), isNull);
      }

      expectBlock(
        testLife(owned: [laptop], age: 5),
        laptop,
        StoreBlockReason.owned,
      );
      expectBlock(testLife(home: room), room, StoreBlockReason.livingHere);
      expectBlock(
        testLife(owned: [gym]),
        gym,
        StoreBlockReason.membershipActive,
      );
      expectBlock(testLife(age: 11), laptop, StoreBlockReason.lifeStage);
      expectBlock(testLife(home: flat), garden, StoreBlockReason.homeKind);
      expectBlock(testLife(), office, StoreBlockReason.homeWithSpaces);
      expectBlock(
        testLife(home: room),
        office,
        StoreBlockReason.homeWithSpaces,
      );
      expectBlock(
        testLife(home: flat, owned: [office]),
        library,
        StoreBlockReason.moreSpaces,
      );
      expectBlock(testLife(money: 1499), laptop, StoreBlockReason.money);
      expectBlock(testLife(money: 599), gym, StoreBlockReason.moneyFirstYear);
      expectBlock(testLife(money: 999), room, StoreBlockReason.moneyFirstYear);
      expectBlock(
        testLife(home: house),
        mansion,
        StoreBlockReason.moneyAfterSale,
      );
    });

    test('unlocks at the exact age of the life stage', () {
      expect(engine.blockFor(testLife(age: 12, money: 1500), laptop), isNull);
      expect(engine.blockFor(testLife(age: 18, money: 5000), flat), isNull);
    });

    test('tells how much money and how many spaces are missing', () {
      final StoreBlock money = engine.blockFor(testLife(money: 1400), laptop)!;
      expect(money.missingMoney, 100);
      final StoreBlock spaces = engine.blockFor(
        testLife(home: flat, owned: [office]),
        library,
      )!;
      expect(spaces.freeSpaces, 1);
    });

    test('is closed while an event waits and after death', () {
      final LifeState waiting = testLife(money: 2000).copyWith(
        pendingEvent: const GameEvent(
          id: 'e',
          title: '',
          description: '',
          triggerConditions: EventTriggerConditions(),
          choices: [],
        ),
      );
      final LifeState dead = testLife(money: 2000).copyWith(isDead: true);
      expect(engine.closedReason(waiting), StoreClosedReason.event);
      expect(engine.closedReason(dead), StoreClosedReason.death);
      expect(engine.buy(waiting, laptop), isNull);
      expect(engine.buy(dead, laptop), isNull);
    });
  });

  group('selling', () {
    test('objects are worth half, and less as they wear out', () {
      final LifeState state = testLife(owned: [laptop, office], boughtYear: 29);
      expect(sellValue(state, laptop), 450);
      expect(sellValue(state, office), 500);
    });

    test(
      'homes change with the years owned and the country, minus the cost',
      () {
        const StoreCountryConfig falling = StoreCountryConfig(
          countryCode: 'x',
          currencySymbol: '¥',
          homeYearlyRate: -0.02,
          homeMinValueShare: 0.4,
        );
        LifeState owning(int years) =>
            testLife(home: house, boughtYear: 31 - years);
        expect(sellValue(owning(0), house), 95000);
        expect(sellValue(owning(10), house), 115804);
        final StoreEngine inFalling = testStoreEngine(country: falling);
        expect(sellValue(owning(10), house, inEngine: inFalling), 77622);
        expect(
          sellValue(owning(31), house, inEngine: inFalling),
          greaterThan(38000),
        );
        final LifeState veryLong = testLife(
          home: house,
          currentYear: 90,
          boughtYear: 1,
        );
        expect(sellValue(veryLong, house, inEngine: inFalling), 38000);
      },
    );

    test('pays, removes the object and logs it', () {
      final LifeState state = engine
          .letGo(testLife(owned: [laptop, gym]), 'laptop')!
          .state;
      expect(state.money, 750);
      expect(ownedIdsOf(state), ['gym']);
      expect(storeLogsOf(state), [r'You sold your laptop for $750.']);
    });

    test('cancelling a membership costs and gives nothing', () {
      final LifeState state = engine
          .letGo(testLife(money: 10, owned: [gym]), 'gym')!
          .state;
      expect(state.money, 10);
      expect(ownedIdsOf(state), isEmpty);
    });
  });

  group('moving home', () {
    test('keeps what fits in the order bought and sells the rest', () {
      final LifeState state = testLife(
        money: 5000,
        home: house,
        owned: [garden, office, library, laptop],
      );
      final StoreHomeMove move = engine.planMove(state, flat);
      expect(move.kept.map((StoreHolding holding) => holding.item.id), [
        'office',
      ]);
      expect(
        move.sold.map((StoreSale sale) => (sale.holding.item.id, sale.amount)),
        [('garden', 2000), ('library', 1000)],
      );
      final LifeState after = buy(state, flat);
      expect(after.money, 5000 + 95000 + 3000);
      expect(ownedIdsOf(after), ['flat', 'office', 'laptop']);
      expect(storeLogsOf(after), [
        r'You sold your house for $95,000.',
        r"You sold what didn't fit in the new home for $3,000: "
            'garden and library.',
        r'You moved into a flat. The rent is $5,000 a year.',
      ]);
    });

    test('the sales count towards the new home and its first rent', () {
      expect(
        engine
            .blockFor(testLife(money: 104999, home: house), mansion)!
            .missingMoney,
        1,
      );
      final LifeState after = buy(
        testLife(money: 105000, home: house),
        mansion,
      );
      expect(after.money, 0);
      expect(engine.blockFor(testLife(home: house), flat), isNull);
    });

    test('leaving a home sells every home object', () {
      final LifeState after = engine
          .letGo(testLife(home: flat, owned: [office, laptop]), 'flat')!
          .state;
      expect(after.money, 500);
      expect(ownedIdsOf(after), ['laptop']);
      expect(storeLogsOf(after), [
        'You moved out of your flat.',
        'With no space left for them, you sold your home objects for '
            r'$500: office.',
        'You went back to the family home.',
      ]);
    });
  });
}
