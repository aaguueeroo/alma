import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/simulation/relationship_processor.dart';
import 'package:alma/core/simulation/habit_processor.dart';
import 'package:alma/core/engine/time_engine.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/education_engine.dart';
import 'package:alma/core/engine/work_engine.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/engine/health_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/rules/trait_rules.dart';
import 'package:alma/core/rules/habit_rules.dart';
import 'package:alma/core/rules/moral_impact_tuning.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/enums/action_category.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/hidden_metric_type.dart';
import 'package:alma/core/models/enums/moral_impact_source.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/app/constants/time_constants.dart';

import '../../helpers/event_fixtures.dart';

void main() {
  late ActionProcessor processor;
  late EventEngine eventEngine;
  late SeededRandom rng;

  setUp(() {
    final probabilityEngine = ProbabilityEngine();
    eventEngine = EventEngine(
      probabilityEngine: probabilityEngine,
      socialEngine: SocialEngine(),
      eventChance: 1,
    );
    processor = ActionProcessor(
      timeEngine: TimeEngine(),
      healthEngine: HealthEngine(),
      eventEngine: eventEngine,
      educationEngine: EducationEngine(),
      workEngine: WorkEngine(),
      socialEngine: SocialEngine(),
      traitRules: TraitRules(),
      relationshipProcessor: RelationshipProcessor(),
      habitProcessor: HabitProcessor(habitRules: HabitRules()),
    );
    rng = SeededRandom(42);
  });

  LifeState createTestState() {
    return LifeState(
      currentYear: 1,
      age: 20,
      health: 80,
      money: 100,
      timeRemaining: kDaysPerYear,
      skills: const SkillSet(),
      traits: [],
      habits: [],
      relationships: [],
      sections: [],
      hiddenMetrics: const HiddenMetrics(),
    );
  }

  group('ActionProcessor', () {
    GameAction actionCalled(String id, {int healthEffect = 0}) => GameAction(
      id: id,
      name: id,
      description: id,
      category: ActionCategory.education,
      timeCost: 10,
      healthEffect: healthEffect,
    );

    test('an event that follows an action comes after that one only', () {
      eventEngine.loadEvents([
        buildEvent(
          id: 'exam_leak',
          conditions: const EventTriggerConditions(
            triggerAfterActionIds: ['study'],
          ),
        ),
      ]);
      String? eventAfter(String actionId) => processor
          .performAction(createTestState(), actionCalled(actionId), rng)
          .pendingEvent
          ?.id;
      expect(eventAfter('study'), 'exam_leak');
      expect(eventAfter('sleep'), isNull);
    });

    test('a life that ends gets no more events', () {
      eventEngine.loadEvents([
        for (final phase in EventTriggerPhase.values)
          buildEvent(
            id: phase.name,
            conditions: EventTriggerConditions(triggerPhase: phase),
          ),
      ]);
      final LifeState dying = processor.performAction(
        createTestState().copyWith(health: 5),
        actionCalled('fall', healthEffect: -10),
        rng,
      );
      expect((dying.isDead, dying.pendingEvent), (true, null));
      expect(processor.processNextYear(dying, rng), dying);
      expect(processor.performAction(dying, actionCalled('study'), rng), dying);
    });

    test('an event that was already waiting does not save from death', () {
      final LifeState after = processor.performAction(
        createTestState().copyWith(
          health: 5,
          pendingEvent: buildEvent(id: 'waiting'),
        ),
        actionCalled('fall', healthEffect: -10),
        rng,
      );
      expect(after.isDead, isTrue);
    });

    test('performAction reduces time', () {
      final state = createTestState();
      final action = GameAction(
        id: 'study',
        name: 'Study',
        description: 'Study hard',
        category: ActionCategory.education,
        timeCost: 43,
      );
      final result = processor.performAction(state, action, rng);
      expect(result.timeRemaining, lessThan(kDaysPerYear));
    });

    test('performAction throws when not enough time remaining', () {
      final state = createTestState().copyWith(timeRemaining: 10);
      final action = GameAction(
        id: 'study',
        name: 'Study',
        description: 'Study hard',
        category: ActionCategory.education,
        timeCost: 50,
      );
      expect(
        () => processor.performAction(state, action, rng),
        throwsStateError,
      );
    });

    test('performAction applies skill changes', () {
      final state = createTestState();
      final action = GameAction(
        id: 'study',
        name: 'Study',
        description: 'Study hard',
        category: ActionCategory.education,
        timeCost: 43,
        skillEffects: const {SkillType.intelligence: 5},
      );
      final result = processor.performAction(state, action, rng);
      expect(
        result.skills.intelligence,
        greaterThan(state.skills.intelligence),
      );
    });

    test('performAction applies hidden metric changes', () {
      final state = createTestState();
      final action = GameAction(
        id: 'help',
        name: 'Help',
        description: 'Help someone',
        category: ActionCategory.social,
        timeCost: 10,
        hiddenMetricEffects: const {HiddenMetricType.compassion: 3.0},
      );
      final result = processor.performAction(state, action, rng);
      expect(
        result.hiddenMetrics.compassion,
        greaterThan(state.hiddenMetrics.compassion),
      );
    });

    test('performAction records the action\'s moral impacts', () {
      final state = createTestState();
      final action = GameAction(
        id: 'help',
        name: 'Help',
        description: 'Help someone',
        category: ActionCategory.social,
        timeCost: 11,
        moralImpactTemplates: const [
          MoralImpactTemplate(axis: SoulSubjectType.compassion, weight: 1.0),
        ],
      );
      final result = processor.performAction(state, action, rng);
      expect(result.moralImpacts, hasLength(1));
      expect(result.moralImpacts.single.axis, SoulSubjectType.compassion);
      expect(result.moralImpacts.single.source, MoralImpactSource.action);
      expect(result.moralImpacts.single.effectiveImpact, greaterThan(0));
    });

    test('an event counts by its own scale, with no cap, whatever the actions gave', () {
      const MoralImpactTemplate kindness = MoralImpactTemplate(
        axis: SoulSubjectType.compassion,
        weight: 2.0,
      );
      final GameAction help = actionCalled(
        'help',
      ).copyWith(timeCost: 1, moralImpactTemplates: const [kindness]);
      LifeState state = createTestState();
      double total(MoralImpactSource source) => state.moralImpacts
          .where((MoralImpact i) => i.source == source)
          .fold(0, (double sum, MoralImpact i) => sum + i.effectiveImpact);
      void helpALot() {
        for (int i = 0; i < 20; i++) {
          state = processor.performAction(state, help, rng);
        }
      }

      helpALot();
      const double cap = MoralImpactTuning.maxActionImpactPerAxisPerYear;
      expect(total(MoralImpactSource.action), closeTo(cap, 1e-9));
      const double ofEvent = 2 * cap;
      final GameEvent event = buildEvent(
        consequences: EventConsequences(
          moralImpactTemplates: [
            kindness.copyWith(
              weight: ofEvent / MoralImpactTuning.eventImpactScale,
            ),
          ],
        ),
      );
      (state, _) = eventEngine.resolveEvent(state, event, 0, rng);
      expect(total(MoralImpactSource.event), closeTo(ofEvent, 1e-9));
      helpALot();
      expect(total(MoralImpactSource.action), closeTo(cap, 1e-9));
      expect(total(MoralImpactSource.event), closeTo(ofEvent, 1e-9));
    });

    test('performAction is deterministic with same seed', () {
      final state = createTestState();
      final action = GameAction(
        id: 'study',
        name: 'Study',
        description: 'Study hard',
        category: ActionCategory.education,
        timeCost: 43,
        skillEffects: const {SkillType.intelligence: 3},
      );
      final rng1 = SeededRandom(42);
      final rng2 = SeededRandom(42);
      final result1 = processor.performAction(state, action, rng1);
      final result2 = processor.performAction(state, action, rng2);
      expect(result1.skills.intelligence, equals(result2.skills.intelligence));
      expect(result1.timeRemaining, equals(result2.timeRemaining));
      expect(result1.traits, equals(result2.traits));
    });

    test('processNextYear increments year and age', () {
      final state = createTestState();
      final result = processor.processNextYear(state, rng);
      expect(result.currentYear, 2);
      expect(result.age, 21);
      expect(result.timeRemaining, kDaysPerYear);
    });

    test('death occurs when health reaches zero', () {
      final state = createTestState().copyWith(health: 5);
      final action = GameAction(
        id: 'risky',
        name: 'Risky',
        description: 'Risky action',
        category: ActionCategory.health,
        timeCost: 10,
        healthEffect: -10,
      );
      final result = processor.performAction(state, action, rng);
      expect(result.health, 0);
    });
  });
}
