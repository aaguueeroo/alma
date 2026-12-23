import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/enums/trait_type.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/models/enums/hidden_metric_type.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/health/health_predisposition.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/rules/moral_impact_tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

final EventEngine _engine = EventEngine(
  probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(),
);

void main() {
  test('an outcome is rolled by its weight and by the seed', () {
    final GameEvent event = buildEvent(
      outcomes: const [
        EventOutcome(
          weight: 3,
          logMessage: 'You won.',
          consequences: EventConsequences(moneyChange: 100),
        ),
        EventOutcome(logMessage: 'You lost.'),
        EventOutcome(weight: 0, logMessage: 'Impossible.'),
      ],
    );
    final LifeState state = buildLifeState();
    int won = 0;
    for (int seed = 0; seed < 400; seed++) {
      final (LifeState after, EventOutcome outcome) = _engine.resolveEvent(
        state,
        event,
        0,
        SeededRandom(seed),
      );
      expect(after.logs.single.message, outcome.logMessage);
      expect(outcome.logMessage, isNot('Impossible.'));
      final bool isWin = outcome.logMessage == 'You won.';
      expect(after.money, state.money + (isWin ? 100 : 0));
      expect(
        _engine.resolveEvent(state, event, 0, SeededRandom(seed)).$2,
        outcome,
      );
      if (isWin) won++;
    }
    expect(won, closeTo(300, 45));
  });

  test('the luck that brought an event does not decide its outcome', () {
    final EventEngine engine = EventEngine(
      probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(),
      eventChance: 0.1,
    );
    final GameEvent event = buildEvent(
      outcomes: const [
        EventOutcome(logMessage: 'Heads.'),
        EventOutcome(logMessage: 'Tails.'),
      ],
    );
    engine.loadEvents([event]);
    final LifeState state = buildLifeState();
    int happened = 0;
    int heads = 0;
    for (int seed = 0; seed < 4000; seed++) {
      final GameEvent? pending = engine
          .checkTriggers(
            state,
            SeededRandom(seed),
            triggerPhaseFilter: EventTriggerPhase.afterAction,
          )
          .pendingEvent;
      if (pending == null) continue;
      happened++;
      final EventOutcome outcome = engine
          .resolveEvent(state, pending, 0, SeededRandom(seed))
          .$2;
      if (outcome.logMessage == 'Heads.') heads++;
    }
    expect(heads / happened, closeTo(0.5, 0.1));
  });

  test('health changes move the health the player sees, down to death', () {
    final LifeState state = buildLifeState().copyWith(
      healthState: const HealthState(
        physicalHealth: 70,
        mentalHealth: 50,
        predisposition: HealthPredisposition(),
      ),
    );
    LifeState after(int change) => _engine
        .resolveEvent(
          state,
          buildEvent(consequences: EventConsequences(healthChange: change)),
          0,
          SeededRandom(1),
        )
        .$1;
    expect(after(-25).displayHealth, 35);
    expect(after(-25).isDead, isFalse);
    expect(after(-70).isDead, isTrue);
    expect(after(-70).logs, hasLength(2));
  });

  test('what one half of health cannot lose or gain, the other does', () {
    HealthState healthAfter(double physical, double mental, int change) => _engine
        .resolveEvent(
          buildLifeState().copyWith(
            healthState: HealthState(
              physicalHealth: physical,
              mentalHealth: mental,
              predisposition: const HealthPredisposition(),
            ),
          ),
          buildEvent(consequences: EventConsequences(healthChange: change)),
          0,
          SeededRandom(1),
        )
        .$1
        .healthState!;
    for (final (double physical, double mental, int change, double p, double m)
        in [
          (70.0, 50.0, -25, 45.0, 25.0),
          (80.0, 0.0, -10, 60.0, 0.0),
          (5.0, 45.0, -20, 0.0, 10.0),
          (5.0, 45.0, -25, 0.0, 0.0),
          (60.0, 100.0, 10, 80.0, 100.0),
          (100.0, 60.0, 10, 100.0, 80.0),
          (95.0, 95.0, 10, 100.0, 100.0),
        ]) {
      final HealthState after = healthAfter(physical, mental, change);
      expect((after.physicalHealth, after.mentalHealth), (p, m));
    }
  });

  test('a deadly outcome ends the life, after its own log line', () {
    final (LifeState after, _) = _engine.resolveEvent(
      buildLifeState(),
      buildEvent(
        logMessage: 'You walked onto the ice.',
        consequences: const EventConsequences(causesDeath: true),
      ),
      0,
      SeededRandom(1),
    );
    expect(after.isDead, isTrue);
    expect(after.causeOfDeath, 'Event: Title of event');
    expect(after.logs, hasLength(2));
    expect(after.logs.first.message, 'You walked onto the ice.');
    expect(after.logs.last.message, contains('Title of event'));
    expect(after.logs.last.category, LogCategory.life);
  });

  test('every other consequence reaches the life', () {
    final LifeState state = buildLifeState(
      year: 12,
      people: [buildPerson('Ana')],
    );
    final (LifeState after, _) = _engine.resolveEvent(
      state,
      buildEvent(
        consequences: const EventConsequences(
          skillChanges: {SkillType.creativity: 4},
          hiddenMetricChanges: {HiddenMetricType.loyalty: 0.5},
          traitChance: {TraitType.brave: 1, TraitType.calm: 0},
          moralImpactTemplates: [
            MoralImpactTemplate(
              axis: SoulSubjectType.courage,
              weight: 2,
              wasDifficult: true,
            ),
          ],
          relationshipTargetId: 'npc_Ana',
          relationshipChange: 7,
        ),
      ),
      0,
      SeededRandom(1),
    );
    expect(after.skills.creativity, state.skills.creativity + 4);
    expect(after.hiddenMetrics.loyalty, state.hiddenMetrics.loyalty + 0.5);
    expect(after.traits, [TraitType.brave]);
    expect(after.moralImpacts, const [
      MoralImpact(
        axis: SoulSubjectType.courage,
        weight: 2,
        contextMultiplier: MoralImpactTuning.eventImpactScale,
        year: 12,
        wasDifficult: true,
      ),
    ]);
    expect(after.knownRelationships.single.value, 57);
    expect(after.logs.single.tags, contains('npc:npc_Ana'));
  });

  test('a health event logs under Health', () {
    final EventEngine engine = EventEngine(
      probabilityEngine: ProbabilityEngine(),
      socialEngine: buildSocialEngine(),
    )..loadHealthEventIds({'flu'});
    LogCategory categoryOf(String id) => engine
        .resolveEvent(buildLifeState(), buildEvent(id: id), 0, SeededRandom(1))
        .$1
        .logs
        .single
        .category;
    expect(categoryOf('flu'), LogCategory.health);
    expect(categoryOf('letter'), LogCategory.event);
  });
}
