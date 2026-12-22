import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/life/event_dialog.dart';
import 'package:alma/ui/life/store/my_things_screen.dart';
import 'package:alma/ui/life/store/store_item_screen.dart';
import 'package:alma/ui/life/store/widgets/owned_item_card_widget.dart';
import 'package:alma/ui/life/store/widgets/store_message_widget.dart';

import '../../../helpers/store_app.dart';
import '../../../helpers/store_fixtures.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.hitTestable().last);
  await tester.pumpAndSettle();
}

/// Scrolls the shelf to an item and opens it.
Future<void> _openItem(WidgetTester tester, String name) async {
  final Finder item = find.text(name);
  await tester.scrollUntilVisible(
    item,
    100,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await _tap(tester, item);
}

/// Taps twice before the app can react to the first tap.
Future<void> _doubleTap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.hitTestable().last);
  await tester.tap(finder.last, warnIfMissed: false);
  await tester.pumpAndSettle();
}

const GameEvent _event = GameEvent(
  id: 'e',
  title: 'A letter',
  description: '',
  triggerConditions: EventTriggerConditions(),
  choices: [
    EventOption(description: 'Open it', consequences: EventConsequences()),
  ],
);

void main() {
  testWidgets('buys an object and sells it from My Things', (tester) async {
    final FakeLifeRepository repository = await pumpStore(
      tester,
      testLife(money: 2000),
    );
    // An adult's store opens on Home, with the currency of the country.
    expect(find.text('You have ¥2,000'), findsOneWidget);
    expect(find.text('Flat'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilterChip, 'Work'));
    await _tap(tester, find.text('Laptop'));
    await _tap(tester, find.text('Buy'));
    expect(find.text('Buy a laptop?'), findsOneWidget);
    await _doubleTap(tester, find.text('Buy'));

    // Back on the same shelf, once bought.
    expect(find.text('You have ¥500'), findsOneWidget);
    expect(find.text('You bought a laptop for ¥1,500.'), findsOneWidget);
    expect(find.text('Owned'), findsOneWidget);
    expect(ownedIdsOf(repository.saved!.state), ['laptop']);

    await _tap(tester, find.text('Laptop'));
    await _tap(tester, find.text('My Things'));
    expect(find.text('Sells for ¥750'), findsOneWidget);
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Sell'));
    await _tap(tester, find.widgetWithText(TextButton, 'Sell'));
    expect(find.text('You have ¥1,250'), findsOneWidget);
    expect(ownedIdsOf(repository.saved!.state), isEmpty);

    // From the empty view, straight back to the shelves.
    await _tap(tester, find.text('Go to Store'));
    expect(find.widgetWithText(FilterChip, 'Work'), findsOneWidget);
  });

  testWidgets('a child starts on a shelf with something for a child', (
    tester,
  ) async {
    await pumpStore(tester, testLife(age: 5));
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Work'))
          .selected,
      isTrue,
    );
    await _tap(tester, find.text('Laptop'));
    expect(find.text('Unlocks as a teenager'), findsOneWidget);
    expect(find.text('Buy'), findsNothing);
  });

  testWidgets('closes while an event waits for an answer', (tester) async {
    await pumpStore(tester, testLife(money: 2000, owned: [laptop]));
    await _tap(tester, find.text('My Things'));
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(MyThingsScreen)),
    );
    final LifeState life = container
        .read(lifeControllerProvider)
        .currentLife!
        .state;
    await container
        .read(lifeControllerProvider.notifier)
        .updateLifeState(life.copyWith(pendingEvent: _event));
    await tester.pumpAndSettle();
    // The event is asked on top of the store and must stay there.
    expect(find.byType(EventDialog), findsOneWidget);
    expect(find.text('Sell'), findsNothing);
    // If it goes without an answer, only the closed store is left.
    Navigator.of(tester.element(find.byType(EventDialog))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(MyThingsScreen), findsNothing);
    expect(find.textContaining("Answer this year's event"), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets('the buttons of a long confirmation stay in sight', (
    tester,
  ) async {
    await pumpStore(
      tester,
      testLife(home: house, owned: [garden, office, library, kitchen]),
      size: const Size(320, 568),
      textScale: 2,
    );
    await _openItem(tester, 'Flat');
    await _tap(tester, find.text('Rent'));
    expect(find.text('Move Home').hitTestable(), findsOneWidget);
    expect(find.text('Stay').hitTestable(), findsOneWidget);
    expect(find.text('Garden: ¥2,000'), findsOneWidget);
    await _tap(tester, find.text('Stay'));
    expect(find.text('You have ¥0').hitTestable(), findsOneWidget);
  });

  testWidgets('every screen fits a small phone with text at 200%', (
    tester,
  ) async {
    await pumpStore(
      tester,
      testLife(home: house, owned: [garden, office, laptop, gym, car]),
      size: const Size(320, 568),
      textScale: 2,
    );
    for (final StoreItem item in [house, mansion]) {
      await _openItem(tester, item.name);
      await _tap(tester, find.byType(BackButton));
    }
    await _tap(tester, find.text('My Things'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('Cancel Membership').hitTestable(), findsOneWidget);
  });

  testWidgets('an event left without an answer is asked again', (tester) async {
    final FakeLifeRepository repository = await pumpStore(
      tester,
      testLife().copyWith(pendingEvent: _event),
      location: '/life',
    );
    expect(find.byType(EventDialog), findsOneWidget);
    await _tap(tester, find.text('Open it'));
    expect(find.byType(EventDialog), findsNothing);
    expect(repository.saved!.state.pendingEvent, isNull);
    await _tap(tester, find.byIcon(Icons.store_outlined));
    expect(find.byType(FilterChip), findsWidgets);
  });

  testWidgets('a second tap on a confirmation never lands behind it', (
    tester,
  ) async {
    // At this height a card of the shelf is right behind the button.
    await pumpStore(tester, testLife(money: 90000), size: const Size(393, 800));
    await _tap(tester, find.widgetWithText(FilterChip, 'Work'));
    await _tap(tester, find.text('Laptop'));
    await _tap(tester, find.text('Buy'));
    final Offset confirm = tester.getCenter(find.text('Buy').hitTestable());
    await tester.tapAt(confirm);
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(confirm);
    }
    await tester.pumpAndSettle();
    expect(find.byType(StoreItemScreen), findsNothing);
    expect(find.text('You bought a laptop for ¥1,500.'), findsOneWidget);
  });

  testWidgets('the message leaves the last card in reach and goes on leaving', (
    tester,
  ) async {
    await pumpStore(
      tester,
      testLife(owned: [office, laptop, car, tools, weights]),
      size: const Size(320, 568),
    );
    await _tap(tester, find.text('My Things'));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Sell').first);
    await _tap(tester, find.widgetWithText(TextButton, 'Sell'));
    final Finder message = find.byType(StoreMessageWidget);
    expect(message, findsOneWidget);
    // Twice, as the list only knows its full length near the end.
    for (int i = 0; i < 2; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
    }
    final Finder lastCard = find.byType(OwnedItemCardWidget).last;
    expect(
      tester.getBottomLeft(lastCard).dy,
      lessThan(tester.getTopLeft(message).dy),
    );
    await _tap(tester, find.byType(BackButton));
    expect(message, findsNothing);
  });

  testWidgets('the chosen shelf stays in sight with text at 200%', (
    tester,
  ) async {
    await pumpStore(
      tester,
      testLife(money: 90000),
      size: const Size(320, 568),
      textScale: 2,
    );
    final Finder health = find.widgetWithText(FilterChip, 'Health');
    void expectInSight() {
      expect(tester.getTopLeft(health).dx, greaterThanOrEqualTo(0));
      expect(tester.getTopRight(health).dx, lessThanOrEqualTo(320));
    }

    await tester.ensureVisible(health);
    await tester.pumpAndSettle();
    await _tap(tester, health);
    expectInSight();
    // Left out of sight, it is back when the player returns to the store.
    await tester.drag(health, const Offset(1000, 0));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('My Things'));
    await _tap(tester, find.byType(BackButton));
    expectInSight();
  });
}
