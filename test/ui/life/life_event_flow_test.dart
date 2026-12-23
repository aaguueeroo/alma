import 'dart:async';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/router.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/ui/menu/main_menu_screen.dart';
import 'package:alma/ui/soul/game_over_screen.dart';
import 'package:alma/ui/soul/nirvana_screen.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/life/life_summary_screen.dart';
import 'package:alma/ui/soul/soul_home_screen.dart';
import 'package:alma/core/models/education/education_prompt.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/work/work_prompt.dart';
import 'package:alma/core/models/work/work_prompt_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:alma/ui/life/event_dialog.dart';
import 'package:alma/ui/life/event_result_dialog.dart';
import 'package:alma/ui/life/widgets/life_action_tile_widget.dart';
import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/debug/debug_trigger_result.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/life/life_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/life_container.dart';

/// Opens the life screen with a life already loaded, as Continue does.
Future<ProviderContainer> _openLife(
  WidgetTester tester, {
  LifeState Function(LifeState state)? change,
  FakeLifeRepository? lives,
  FakeSoulRepository? souls,
  Soul? soul,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final ProviderContainer container = buildLifeContainer(
    lives: lives,
    souls: souls,
  );
  await container.read(soulRepositoryProvider).updateSoul(soul ?? buildSoul());
  await container.read(soulControllerProvider.notifier).selectSoul(kSoulId);
  final LifeState state = buildLifeState(
    people: [buildPerson('Leo', gender: Gender.male)],
  ).copyWith(lifeData: {'name': 'Player'});
  await tester.runAsync(
    () => container
        .read(lifeControllerProvider.notifier)
        .loadLife(buildLife(change?.call(state) ?? state)),
  );
  final GoRouter router = GoRouter(
    routes: appRouter.configuration.routes,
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
  unawaited(router.push('/soul'));
  await tester.pumpAndSettle();
  unawaited(router.push('/life'));
  await tester.pumpAndSettle();
  return container;
}

/// The summary is open and has cost one life. Leaving it goes back to the soul,
/// and nothing can happen in that life any more, nor cost another one.
Future<void> _leaveSummaryOnce(
  WidgetTester tester,
  ProviderContainer container,
  FakeLifeRepository lives,
  FakeSoulRepository souls,
) async {
  void expectOneLifeSpent() {
    expect(souls.souls[kSoulId]!.remainingLives, kDefaultMaxLives - 1);
    expect(souls.souls[kSoulId]!.metaStats['totalLivesLived'], 1);
    expect(lives.lives[kLifeId]!.isComplete, isTrue);
  }

  expect(find.byType(LifeSummaryScreen), findsOneWidget);
  expect(find.byType(LifeShellScreen, skipOffstage: false), findsNothing);
  expectOneLifeSpent();

  await tester.tap(find.byIcon(Icons.arrow_back));
  await tester.pumpAndSettle();
  expect(find.byType(SoulHomeScreen), findsOneWidget);
  expect(find.byType(LifeSummaryScreen), findsNothing);

  final LifeController life = container.read(lifeControllerProvider.notifier);
  final Life ended = container.read(lifeControllerProvider).currentLife!;
  expect(ended.isComplete, isTrue);
  expect(ended.state.pendingEvent, isNull);
  expect(
    await container
        .read(debugControllerProvider)
        .debugTriggerEvent(buildEvent()),
    DebugTriggerResult.impossible,
  );
  await life.progressYear();
  await life.performAction(life.getNpcActions('npc_Leo').first);
  await tester.pumpAndSettle();
  expect(container.read(lifeControllerProvider).currentLife, ended);
  expect(
    await container.read(soulControllerProvider.notifier).completeLife(ended),
    isNull,
  );
  expectOneLifeSpent();

  await _systemBack(tester);
  expect(find.byType(MainMenuScreen), findsOneWidget);
}

/// The Android back button.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  for (final (String how, Soul soul, Type end) in [
    ('more lives', buildSoul(), SoulHomeScreen),
    ('no life left', buildSoul(remainingLives: 1), GameOverScreen),
    ('every subject passed', buildSoul(isPassed: true), NirvanaScreen),
  ]) {
    testWidgets('after a life, with $how, the menu is one step away', (
      WidgetTester tester,
    ) async {
      await _openLife(
        tester,
        soul: soul,
        change: (LifeState s) => s.copyWith(age: kMaxAge - 1),
      );
      await tester.tap(find.text('Next Year'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(end), findsOneWidget);
      expect(
        find.byType(SoulHomeScreen, skipOffstage: false),
        findsOneWidget,
      );
      if (end == SoulHomeScreen) {
        await _systemBack(tester);
      } else {
        await tester.tap(find.text('Return to Menu'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(MainMenuScreen), findsOneWidget);
      expect(find.byType(SoulHomeScreen, skipOffstage: false), findsNothing);
    });
  }

  testWidgets('an enrollment that does not fit in the year can wait for the '
      'next one', (WidgetTester tester) async {
    final ProviderContainer container = await _openLife(
      tester,
      change: (LifeState s) => s.copyWith(
        timeRemaining: 68,
        educationState: const EducationState(
          pendingPrompt: EducationPrompt(
            title: 'Pick a school',
            description: 'It is time.',
            availablePrograms: [kProgram],
          ),
        ),
        workState: const WorkState(
          pendingPrompt: WorkPrompt(
            type: WorkPromptType.fired,
            title: 'You were fired',
            description: 'Clear your desk.',
          ),
        ),
      ),
    );
    final LifeController life = container.read(lifeControllerProvider.notifier);
    container.read(eventEngineProvider).loadEvents([]);
    expect(
      find.text('Not enough time left this year: studying takes 87 days.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Law'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a school'), findsOneWidget);

    await tester.tap(find.text('Decide next year'));
    await tester.pumpAndSettle();
    expect(find.text('You were fired'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await life.performAction(life.getNpcActions('npc_Leo').first);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await life.progressYear();
    await tester.pumpAndSettle();
    expect(find.text('Decide next year'), findsNothing);
    await tester.tap(find.text('Law'));
    await tester.pumpAndSettle();
    expect(life.currentEnrollment!.programName, 'Law');
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('the debug screen says what came of its button', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _openLife(tester);
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(LifeShellScreen)),
    );
    container.read(eventEngineProvider).loadEvents([buildEvent()]);
    Future<void> trigger() async {
      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();
    }

    unawaited(router.push('/debug/events'));
    await tester.pumpAndSettle();
    await trigger();
    expect(find.byType(EventDialog), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();

    router.go('/debug/events');
    await tester.pumpAndSettle();
    await trigger();
    expect(find.text('The event is waiting in the life'), findsOneWidget);
    ScaffoldMessenger.of(
      tester.element(find.text('Trigger')),
    ).clearSnackBars();
    await trigger();
    expect(
      find.text('An event is already waiting: open the life to answer it'),
      findsOneWidget,
    );
    final DebugController debug = container.read(debugControllerProvider);
    final LifeController life = container.read(lifeControllerProvider.notifier);
    final GameAction action = life.getNpcActions('npc_Leo').first;
    expect(await debug.debugPerformAction(action), isFalse);
    await life.resolveEvent(0);
    expect(await debug.debugPerformAction(action), isTrue);
  });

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
    expect(
      await debug.debugTriggerEvent(event),
      DebugTriggerResult.triggered,
    );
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

    await tester.tap(find.text('Social'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leo'));
    await tester.pumpAndSettle();
    final Finder inHistory = find.textContaining(
      'You refused to lie for Leo.',
      findRichText: true,
    );
    expect(inHistory, findsOneWidget);

    final DebugTriggerResult withNobody = await debug.debugTriggerEvent(
      event.copyWith(cast: {'friend': kFriendSlot.copyWith(minAge: 200)}),
    );
    expect(withNobody, DebugTriggerResult.impossible);
  });

  for (final (String how, EventConsequences deadly) in [
    ('an outcome', const EventConsequences(causesDeath: true)),
    ('health at 0', const EventConsequences(healthChange: -100)),
  ]) {
    testWidgets('a life ended by $how shows the result, then its summary, and '
        'costs the soul one life', (WidgetTester tester) async {
      final FakeLifeRepository lives = FakeLifeRepository();
      final FakeSoulRepository souls = FakeSoulRepository();
      final ProviderContainer container = await _openLife(
        tester,
        lives: lives,
        souls: souls,
      );
      final DebugController debug = container.read(debugControllerProvider);
      await debug.debugTriggerEvent(
        buildEvent(
          outcomes: [
            EventOutcome(
              resultDialogText: 'The ice broke.',
              consequences: deadly,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose.'));
      await tester.pumpAndSettle();
      expect(find.text('The ice broke.'), findsOneWidget);
      expect(find.byType(LifeSummaryScreen), findsNothing);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await _leaveSummaryOnce(tester, container, lives, souls);
    });
  }

  testWidgets('a life ended by the turn of the year leaves no event waiting '
      'and costs one life', (WidgetTester tester) async {
    final FakeLifeRepository lives = FakeLifeRepository();
    final FakeSoulRepository souls = FakeSoulRepository();
    final ProviderContainer container = await _openLife(
      tester,
      change: (LifeState s) => s.copyWith(age: kMaxAge - 1),
      lives: lives,
      souls: souls,
    );
    container.read(eventEngineProvider).loadEvents([
      buildEvent(
        conditions: const EventTriggerConditions(
          triggerPhase: EventTriggerPhase.yearEnd,
        ),
      ),
    ]);
    await container.read(lifeControllerProvider.notifier).progressYear();
    await tester.pumpAndSettle();
    expect(find.byType(EventDialog), findsNothing);
    await _leaveSummaryOnce(tester, container, lives, souls);
  });

  testWidgets('a life left during its deadly result opens its summary', (
    WidgetTester tester,
  ) async {
    await _openLife(tester, change: (s) => s.copyWith(isDead: true));
    expect(find.byType(LifeSummaryScreen), findsOneWidget);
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

  testWidgets('everything that waited when the game closed is shown, one at a '
      'time', (WidgetTester tester) async {
    final ProviderContainer container = await _openLife(
      tester,
      change: (LifeState s) => s.copyWith(
        pendingEvent: buildEvent(description: 'The phone rings.'),
        educationState: const EducationState(
          pendingPrompt: EducationPrompt(
            title: 'Pick a school',
            description: 'It is time.',
            availablePrograms: [],
          ),
        ),
        workState: const WorkState(
          pendingPrompt: WorkPrompt(
            type: WorkPromptType.fired,
            title: 'You were fired',
            description: 'Clear your desk.',
          ),
        ),
      ),
    );
    expect(find.text('The phone rings.'), findsOneWidget);
    expect(find.text('Pick a school'), findsNothing);

    // The Android back button.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('The phone rings.'), findsOneWidget);

    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();
    expect(find.text('The phone rings.'), findsNothing);
    expect(find.text('Pick a school'), findsOneWidget);
    expect(find.text('You were fired'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Pick a school'), findsOneWidget);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.text('You were fired'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    final LifeController life = container.read(lifeControllerProvider.notifier);
    expect(life.hasPendingEvent, isFalse);
    expect(life.hasEducationPrompt, isFalse);
    expect(life.hasWorkPrompt, isFalse);
  });

  testWidgets('the open page of someone who dies offers nothing more', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _openLife(tester);
    await tester.tap(find.text('Social'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leo'));
    await tester.pumpAndSettle();
    expect(find.byType(LifeActionTileWidget), findsNWidgets(4));
    await container
        .read(debugControllerProvider)
        .debugTriggerEvent(
          buildEvent(
            cast: {'friend': kFriendSlot},
            consequences: const EventConsequences(castDeaths: ['friend']),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();
    expect(find.byType(LifeActionTileWidget), findsNothing);
  });

  testWidgets('with a small screen and huge text, every button can be reached', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(375, 667));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> show(Widget dialog) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(375, 667),
            textScaler: TextScaler.linear(3),
          ),
          child: dialog,
        ),
      ),
    );
    final String longText = 'Your boss puts the keys on the table. ' * 5;
    int? chosen;
    await show(
      EventDialog(
        event: buildEvent(description: longText).copyWith(
          choices: [
            for (int i = 0; i < 3; i++)
              EventOption(
                description: 'Choice $i with several more words.',
                outcomes: const [EventOutcome()],
              ),
          ],
        ),
        onChoiceSelected: (int index) => chosen = index,
      ),
    );
    final Finder last = find.text('Choice 2 with several more words.');
    await tester.ensureVisible(last);
    await tester.tap(last);
    expect(chosen, 2);

    await show(EventResultDialog(message: longText));
    await tester.ensureVisible(find.text('OK'));
    expect(find.text('OK').hitTestable(), findsOneWidget);
  });
}
