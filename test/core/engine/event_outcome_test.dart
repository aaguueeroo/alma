import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/health/health_predisposition.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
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
}
