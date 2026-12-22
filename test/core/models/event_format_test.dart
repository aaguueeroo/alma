import 'dart:convert';

import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/event_unlock.dart';
import 'package:alma/core/models/life.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

const Map<String, dynamic> _oldEvent = {
  'id': 'old_event',
  'title': 'Old',
  'description': 'An old event.',
  'triggerConditions': {'minAge': 10, 'baseChance': 1.0},
  'choices': [
    {
      'description': 'Pay.',
      'logMessage': 'You paid.',
      'resultDialogText': 'It is paid.',
      'consequences': {'moneyChange': -20, 'unlockEventId': null},
    },
  ],
};

void main() {
  test('an old choice loads as a choice with one outcome', () {
    final GameEvent event = GameEvent.fromJson(_oldEvent);
    final EventOutcome outcome = event.choices.single.outcomes.single;
    expect(event.choices.single.description, 'Pay.');
    expect(outcome.logMessage, 'You paid.');
    expect(outcome.resultDialogText, 'It is paid.');
    expect(outcome.consequences.moneyChange, -20);
  });

  test('a life saved before this format loads and continues', () {
    final Map<String, dynamic> saved =
        jsonDecode(jsonEncode(buildLifeState())) as Map<String, dynamic>
          ..remove('eventUnlocks')
          ..['unlockedEventIds'] = ['follow_up']
          ..['pendingEvent'] = _oldEvent;
    final LifeState loaded = LifeState.fromJson(saved);
    final EventEngine engine =
        EventEngine(probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(), eventChance: 1)
          ..loadEvents([
            buildEvent(
              id: 'follow_up',
              conditions: const EventTriggerConditions(
                requiredUnlockEventId: 'follow_up',
              ),
            ),
          ]);
    final (LifeState after, _) = engine.resolveEvent(
      loaded,
      loaded.pendingEvent!,
      0,
      SeededRandom(1),
    );
    expect(after.logs.single.message, 'You paid.');
    expect(engine.checkTriggers(after, SeededRandom(1)).pendingEvent?.id, 'follow_up');
  });

  test('a waiting event and its unlocks survive a save', () {
    final LifeState state = buildLifeState(people: [buildPerson('Ana')])
        .copyWith(
          pendingEvent: buildEvent(
            cast: {'friend': const EventCastSlot(minAge: 18)},
          ).copyWith(castNpcIds: {'friend': 'npc_Ana'}),
          eventUnlocks: {
            'next': const EventUnlock(
              year: 3,
              castNpcIds: {'friend': 'npc_Ana'},
            ),
          },
        );
    expect(
      LifeState.fromJson(
        jsonDecode(jsonEncode(state)) as Map<String, dynamic>,
      ),
      state,
    );
  });
}
