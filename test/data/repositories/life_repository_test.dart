import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/data/database/app_database.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

void main() {
  late AppDatabase database;
  late LifeRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = LifeRepository(database: database);
  });
  tearDown(() => database.close());

  Future<LifeState> saveAndLoad(LifeState state) async {
    await repository.saveLife(
      Life(id: 'life', soulId: 'soul', seed: 1, templateId: 't', state: state),
    );
    return (await repository.getLifeById('life'))!.state;
  }

  test('a life loads exactly as it was saved, whatever time is left', () async {
    for (final int days in [0, 1, 60, 100, 101, 365]) {
      final LifeState state = buildLifeState(
        people: [buildPerson('Ana')],
      ).copyWith(timeRemaining: days);
      expect(await saveAndLoad(state), state);
    }
  });

  test('closing the game does not change what happens next', () async {
    final GameEvent coin = buildEvent(
      id: 'coin',
      outcomes: const [
        EventOutcome(logMessage: 'Heads.'),
        EventOutcome(logMessage: 'Tails.'),
      ],
    );
    final EventEngine engine = EventEngine(
      probabilityEngine: ProbabilityEngine(),
      socialEngine: buildSocialEngine(),
      eventChance: 0.5,
    )..loadEvents([buildEvent(id: 'a'), buildEvent(id: 'b')]);
    final LifeState waiting = buildLifeState().copyWith(
      timeRemaining: 60,
      pendingEvent: coin,
    );
    final LifeState loaded = await saveAndLoad(waiting);
    for (int seed = 0; seed < 50; seed++) {
      LifeState play(LifeState state) => engine.checkTriggers(
        engine.resolveEvent(state, coin, 0, SeededRandom(seed)).$1,
        SeededRandom(seed),
        triggerPhaseFilter: EventTriggerPhase.afterAction,
      );
      expect(play(loaded), play(waiting));
    }
  });
}
