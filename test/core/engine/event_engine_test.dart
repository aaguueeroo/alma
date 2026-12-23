import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/app/constants/time_constants.dart';

import '../../helpers/social_engine_fixture.dart';

void main() {
  late EventEngine eventEngine;
  late SeededRandom rng;

  setUp(() {
    eventEngine = EventEngine(
      probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(),
      eventChance: 1,
    );
    rng = SeededRandom(12345);
  });

  LifeState createTestState({
    List<String> eventIdsTriggeredThisYear = const [],
    List<String> eventIdsTriggeredInLife = const [],
    List<String> unlockedEventIds = const [],
  }) {
    return LifeState(
      currentYear: 1,
      age: 25,
      health: 80,
      money: 100,
      timeRemaining: kDaysPerYear,
      skills: const SkillSet(),
      traits: [],
      habits: [],
      relationships: [],
      sections: [],
      hiddenMetrics: const HiddenMetrics(),
      eventIdsTriggeredThisYear: eventIdsTriggeredThisYear,
      eventIdsTriggeredInLife: eventIdsTriggeredInLife,
      unlockedEventIds: unlockedEventIds,
    );
  }

  GameEvent createTestEvent({
    required String id,
    EventTriggerPhase? triggerPhase,
    double baseChance = 1.0,
  }) {
    return GameEvent(
      id: id,
      title: 'Test $id',
      description: 'Description for $id',
      triggerConditions: EventTriggerConditions(
        minAge: 0,
        maxAge: 100,
        baseChance: baseChance,
        triggerPhase: triggerPhase,
      ),
      choices: [
        EventOption(
          description: 'Choice 1',
          outcomes: const [EventOutcome(logMessage: 'You chose option 1.')],
        ),
      ],
    );
  }

  group('EventEngine', () {
    test('same event does not trigger twice in same year', () {
      final event = createTestEvent(id: 'once_per_year');
      eventEngine.loadEvents([event]);
      final stateFresh = createTestState();
      final stateAlreadyTriggered = createTestState(
        eventIdsTriggeredThisYear: ['once_per_year'],
      );
      expect(eventEngine.checkTriggers(stateFresh, rng).pendingEvent, isNotNull);
      expect(
        eventEngine.checkTriggers(
          stateAlreadyTriggered,
          rng,
          triggerPhaseFilter: EventTriggerPhase.afterAction,
        ).pendingEvent,
        isNull,
      );
    });

    test('yearEnd event only eligible when triggerPhaseFilter is yearEnd', () {
      final afterActionEvent = createTestEvent(id: 'after_action');
      final yearEndEvent = createTestEvent(
        id: 'year_end_event',
        triggerPhase: EventTriggerPhase.yearEnd,
      );
      eventEngine.loadEvents([afterActionEvent, yearEndEvent]);
      final state = createTestState();
      final resultAfterAction = eventEngine.checkTriggers(
        state,
        rng,
        triggerPhaseFilter: EventTriggerPhase.afterAction,
      ).pendingEvent;
      final resultYearEnd = eventEngine.checkTriggers(
        state,
        rng,
        triggerPhaseFilter: EventTriggerPhase.yearEnd,
      ).pendingEvent;
      expect(resultAfterAction?.id, 'after_action');
      expect(resultYearEnd?.id, 'year_end_event');
    });

    test('resolveEvent adds event id to eventIdsTriggeredThisYear', () {
      final event = createTestEvent(id: 'resolved_event');
      eventEngine.loadEvents([event]);
      final state = createTestState();
      final (resolved, _) = eventEngine.resolveEvent(state, event, 0, rng);
      expect(resolved.eventIdsTriggeredThisYear, contains('resolved_event'));
      expect(resolved.eventsTriggeredThisYear, 1);
    });

    test('same event does not trigger twice in same life', () {
      final event = createTestEvent(id: 'once_per_life');
      eventEngine.loadEvents([event]);
      final stateNeverTriggered = createTestState();
      final stateAlreadyTriggeredInLife = createTestState(
        eventIdsTriggeredInLife: ['once_per_life'],
      );
      expect(eventEngine.checkTriggers(stateNeverTriggered, rng).pendingEvent, isNotNull);
      expect(
        eventEngine.checkTriggers(
          stateAlreadyTriggeredInLife,
          rng,
          triggerPhaseFilter: EventTriggerPhase.afterAction,
        ).pendingEvent,
        isNull,
      );
    });

    test('resolveEvent adds event id to eventIdsTriggeredInLife', () {
      final event = createTestEvent(id: 'resolved_event');
      eventEngine.loadEvents([event]);
      final state = createTestState();
      final (resolved, _) = eventEngine.resolveEvent(state, event, 0, rng);
      expect(resolved.eventIdsTriggeredInLife, contains('resolved_event'));
    });

    test('resolveEvent adds unlockEventId to unlockedEventIds', () {
      final event = createTestEvent(id: 'unlock_event');
      eventEngine.loadEvents([event]);
      final state = createTestState();
      final choiceWithUnlock = EventOption(
        description: 'Unlock',
        outcomes: const [
          EventOutcome(
            consequences: EventConsequences(unlockEventId: 'future_event'),
            logMessage: 'You unlocked a future event.',
          ),
        ],
      );
      final eventWithUnlock = GameEvent(
        id: event.id,
        title: event.title,
        description: event.description,
        triggerConditions: event.triggerConditions,
        choices: [choiceWithUnlock],
      );
      eventEngine.loadEvents([eventWithUnlock]);
      final (resolved, _) = eventEngine.resolveEvent(state, eventWithUnlock, 0, rng);
      expect(resolved.unlockedEventIds, contains('future_event'));
    });
  });
}
