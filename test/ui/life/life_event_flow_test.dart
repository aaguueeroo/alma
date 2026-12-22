import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/life/life_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/event_fixtures.dart';

class _FakeLifeRepository extends Fake implements LifeRepository {
  @override
  Future<void> saveLife(Life life) async {}
}

/// Opens the life screen with a new life in it.
Future<ProviderContainer> _openLife(
  WidgetTester tester, {
  bool isDead = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lifeRepositoryProvider.overrideWithValue(_FakeLifeRepository()),
    ],
  );
  addTearDown(container.dispose);
  final Life life = Life(
    id: 'life',
    soulId: 'soul',
    seed: 1,
    templateId: 'the_scholar',
    state: buildLifeState(
      people: [buildPerson('Leo', gender: Gender.male)],
    ).copyWith(lifeData: {'name': 'Player'}, isDead: isDead),
  );
  await tester.runAsync(
    () => container.read(lifeControllerProvider.notifier).loadLife(life),
  );
  final GoRouter router = GoRouter(
    initialLocation: '/life',
    routes: [
      GoRoute(path: '/life', builder: (_, _) => const LifeShellScreen()),
      GoRoute(
        path: '/life/summary',
        builder: (_, _) => const Scaffold(body: Text('Summary')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('a debug-triggered event shows its person in the scene, the '
      'result and the log', (WidgetTester tester) async {
    final ProviderContainer container = await _openLife(tester);
    final DebugController debug = container.read(debugControllerProvider);
    final event = buildEvent(
      description: '{friend} calls at midnight.',
      cast: {'friend': kFriendSlot},
      outcomes: const [
        EventOutcome(weight: 0, resultDialogText: 'Never.'),
        EventOutcome(
          resultDialogText: 'You told {friend_object} no.',
          logMessage: 'You refused to lie for {friend}.',
          consequences: EventConsequences(relationshipChanges: {'friend': -10}),
        ),
      ],
    );
    expect(await debug.debugTriggerEvent(event), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Leo calls at midnight.'), findsOneWidget);

    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();
    expect(find.text('You told him no.'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('You refused to lie for Leo.', findRichText: true),
      findsOneWidget,
    );

    final bool happenedWithNobody = await debug.debugTriggerEvent(
      event.copyWith(cast: {'friend': kFriendSlot.copyWith(minAge: 200)}),
    );
    expect(happenedWithNobody, isFalse);
  });

  testWidgets('a deadly outcome is read before the life summary opens', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _openLife(tester);
    await container
        .read(debugControllerProvider)
        .debugTriggerEvent(
          buildEvent(
            outcomes: const [
              EventOutcome(
                resultDialogText: 'The ice broke.',
                consequences: EventConsequences(causesDeath: true),
              ),
            ],
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();
    expect(find.text('The ice broke.'), findsOneWidget);
    expect(find.text('Summary'), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Summary'), findsOneWidget);
  });

  testWidgets('a life left during its deadly result opens its summary', (
    WidgetTester tester,
  ) async {
    await _openLife(tester, isDead: true);
    expect(find.text('Summary'), findsOneWidget);
  });

  testWidgets('a life saved by an older version gets its country and ages', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _openLife(tester);
    final LifeState state = container
        .read(lifeControllerProvider)
        .currentLife!
        .state;
    expect(state.lifeData, {'name': 'Player', 'country': 'Japan'});
    expect(state.socialState!.relationships.single.npc.age, isNotNull);
  });
}
