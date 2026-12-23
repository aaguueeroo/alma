import 'package:alma/ui/life/widgets/relation_filter_chips_widget.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/event_unlock.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

final EventEngine _engine = EventEngine(
  probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(),
  eventChance: 1,
);

GameEvent? _trigger(GameEvent event, LifeState state, {int seed = 1}) {
  _engine.loadEvents([event]);
  return _engine.checkTriggers(state, SeededRandom(seed)).pendingEvent;
}

LifeState _resolve(GameEvent event, LifeState state) =>
    _engine.resolveEvent(state, event, 0, SeededRandom(1)).$1;

GameEvent _friendEvent({
  EventCastSlot slot = kFriendSlot,
  EventConsequences consequences = const EventConsequences(),
}) => buildEvent(cast: {'friend': slot}, consequences: consequences);

/// [consequences] of an event that happened with Ana, the player's friend.
Relationship _anaAfter(EventConsequences consequences) {
  final LifeState state = buildLifeState(people: [buildPerson('Ana')]);
  final GameEvent event = _trigger(
    _friendEvent(consequences: consequences),
    state,
  )!;
  final LifeState after = _resolve(event, state);
  expect(after.relationships.single, after.knownRelationships.single);
  return after.knownRelationships.single;
}

void main() {
  group('who fills a slot', () {
    bool fits(Relationship person, EventCastSlot slot, {int playerAge = 25}) =>
        _trigger(
          _friendEvent(slot: slot),
          buildLifeState(age: playerAge, people: [person]),
        ) !=
        null;

    test('someone of one of its types, as close as it asks', () {
      const EventCastSlot close = EventCastSlot(
        relationshipTypeIds: ['friend'],
        minValue: 40,
        maxValue: 60,
      );
      expect(fits(buildPerson('Ana', value: 40), close), isTrue);
      expect(fits(buildPerson('Ana', value: 39), close), isFalse);
      expect(fits(buildPerson('Ana', value: 61), close), isFalse);
      expect(fits(buildPerson('Ana', type: 'boss'), close), isFalse);
    });

    test('nobody who died or left the life', () {
      final Relationship ana = buildPerson('Ana');
      expect(fits(ana, kFriendSlot), isTrue);
      expect(fits(ana.ended(), kFriendSlot), isFalse);
      expect(
        fits(ana.copyWith(npc: ana.npc.copyWith(isAlive: false)), kFriendSlot),
        isFalse,
      );
    });

    test('someone of the right age today, and never of unknown age', () {
      const EventCastSlot adult = EventCastSlot(
        relationshipTypeIds: ['friend'],
        minAge: 18,
        maxAge: 30,
      );
      final Relationship metAsChildren = buildPerson('Ana', age: 8, metAt: 10);
      expect(fits(metAsChildren, adult, playerAge: 19), isFalse);
      expect(fits(metAsChildren, adult, playerAge: 20), isTrue);
      expect(fits(metAsChildren, adult, playerAge: 33), isFalse);
      expect(fits(buildPerson('Ana'), adult), isFalse);
    });

    test('someone who lives with the player, or who does not', () {
      EventCastSlot living({required bool together}) => kFriendSlot.copyWith(
        cohabiting: together,
      );
      final Relationship apart = buildPerson('Ana');
      final Relationship together = apart.copyWith(cohabiting: true);
      expect(fits(together, living(together: true)), isTrue);
      expect(fits(apart, living(together: true)), isFalse);
      expect(fits(together, living(together: false)), isFalse);
      expect(fits(apart, living(together: false)), isTrue);
    });

    test('a different person each, whatever the order', () {
      final GameEvent event = buildEvent(
        cast: {
          'anyone': kFriendSlot,
          'closest': const EventCastSlot(relationshipTypeIds: ['best_friend']),
        },
      );
      final LifeState state = buildLifeState(
        people: [
          buildPerson('Ana', type: 'best_friend'),
          buildPerson('Leo'),
        ],
      );
      for (int seed = 0; seed < 20; seed++) {
        expect(_trigger(event, state, seed: seed)!.castNpcIds, {
          'anyone': 'npc_Leo',
          'closest': 'npc_Ana',
        });
      }
    });

    test('a seeded pick among everyone who fits', () {
      final LifeState state = buildLifeState(
        people: [for (final n in ['Ana', 'Leo', 'Kim']) buildPerson(n)],
      );
      List<String> picks() => [
        for (int seed = 0; seed < 50; seed++)
          _trigger(_friendEvent(), state, seed: seed)!.castNpcIds['friend']!,
      ];
      expect(picks().toSet(), {'npc_Ana', 'npc_Leo', 'npc_Kim'});
      expect(picks(), picks());
    });
  });

  test('names and pronouns reach the event, the result and the log', () {
    final LifeState state = buildLifeState(
      people: [buildPerson('Leo', gender: Gender.male)],
    );
    final GameEvent event = _trigger(
      buildEvent(
        description:
            '{friend} calls. {friend_subject} lost {friend_possessive} key and '
            'says: "{friend_subject} did, not you." You believe '
            '{friend_object}, {friend_subject} knows.',
        cast: {'friend': kFriendSlot},
        logMessage: 'You helped {friend} find {friend_possessive} key.',
      ),
      state,
    )!;
    expect(
      event.description,
      'Leo calls. He lost his key and says: "He did, not you." You believe '
      'him, he knows.',
    );
    final LifeState after = _resolve(event, state);
    expect(after.logs.single.message, 'You helped Leo find his key.');
    expect(after.logs.single.tags, contains('npc:npc_Leo'));
    expect(after.logs.single.category, LogCategory.event);
  });

  group('what happens to the person', () {
    test('the relationship gets better or worse', () {
      final Relationship ana = _anaAfter(
        const EventConsequences(relationshipChanges: {'friend': -20}),
      );
      expect(ana.value, 30);
      expect(ana.metrics.affection, -20);
    });

    test('it becomes another type of relationship', () {
      final Relationship ana = _anaAfter(
        const EventConsequences(relationshipTypeChanges: {'friend': 'spouse'}),
      );
      expect(ana.displayTypeId, 'spouse');
      expect(
        RelationFilterUtils.applyFilter([ana], RelationFilter.love),
        [ana],
      );
    });

    test('it ends', () {
      final Relationship ana = _anaAfter(
        const EventConsequences(relationshipEnds: ['friend']),
      );
      expect(ana.isActive, isFalse);
      expect(ana.npc.isAlive, isTrue);
    });

    test('they move in or out', () {
      final Relationship ana = _anaAfter(
        const EventConsequences(cohabitingChanges: {'friend': true}),
      );
      expect(ana.cohabiting, isTrue);
    });

    test('they die, and the log says so', () {
      final LifeState state = buildLifeState(people: [buildPerson('Ana')]);
      final GameEvent event = _trigger(
        _friendEvent(
          consequences: const EventConsequences(castDeaths: ['friend']),
        ),
        state,
      )!;
      final LifeState after = _resolve(event, state);
      expect(after.knownRelationships.single.npc.isAlive, isFalse);
      expect(after.knownRelationships.single.isCurrent, isFalse);
      expect(after.logs.last.message, 'Your friend, Ana, died.');
      expect(after.logs.last.tags, ['npc:npc_Ana']);
    });
  });

  group('follow-ups', () {
    final GameEvent first = buildEvent(
      id: 'first',
      cast: {'friend': kFriendSlot},
      consequences: const EventConsequences(unlockEventId: 'second'),
    );
    GameEvent second({
      int? years,
      EventCastSlot friend = const EventCastSlot(),
    }) => buildEvent(
      id: 'second',
      cast: {'friend': friend, 'witness': kFriendSlot},
      conditions: years == null
          ? const EventTriggerConditions(requiredUnlockEventId: 'second')
          : EventTriggerConditions(
              requiredUnlockEventId: 'second',
              minYearsAfterUnlock: years,
            ),
    );
    late LifeState unlocked;
    late String friendId;

    setUp(() {
      final LifeState state = buildLifeState(
        year: 10,
        people: [for (final n in ['Ana', 'Leo', 'Kim']) buildPerson(n)],
      );
      final GameEvent event = _trigger(first, state)!;
      friendId = event.castNpcIds['friend']!;
      unlocked = _resolve(event, state);
    });

    test('come after the years they ask for, one by default', () {
      expect(_trigger(second(), unlocked), isNull);
      expect(_trigger(second(), unlocked.copyWith(currentYear: 11)), isNotNull);
      final GameEvent late = second(years: 5);
      expect(_trigger(late, unlocked.copyWith(currentYear: 14)), isNull);
      expect(_trigger(late, unlocked.copyWith(currentYear: 15)), isNotNull);
    });

    test('bring the same person, whatever the relationship is now', () {
      final LifeState later = unlocked
          .copyWith(currentYear: 11)
          .withUpdatedRelationship(friendId, (r) => r.changedToType('ex'));
      for (int seed = 0; seed < 20; seed++) {
        final GameEvent event = _trigger(second(), later, seed: seed)!;
        expect(event.castNpcIds['friend'], friendId);
        expect(event.castNpcIds['witness'], isNot(friendId));
      }
    });

    test('wait until that person fits what the slot says', () {
      GameEvent? follow(EventCastSlot slot, [Relationship Function(Relationship)? change]) =>
          _trigger(
            second(friend: slot),
            unlocked
                .copyWith(currentYear: 11)
                .withUpdatedRelationship(friendId, change ?? (r) => r),
          );
      expect(follow(kFriendSlot)!.castNpcIds['friend'], friendId);
      expect(follow(kFriendSlot, (r) => r.changedToType('ex')), isNull);
      expect(follow(const EventCastSlot(minValue: 60)), isNull);
      expect(
        follow(const EventCastSlot(minValue: 60), (r) => r.copyWith(value: 60)),
        isNotNull,
      );
      expect(follow(const EventCastSlot(cohabiting: true)), isNull);
      expect(follow(const EventCastSlot(cohabiting: false)), isNotNull);
      expect(
        follow(
          const EventCastSlot(cohabiting: false),
          (r) => r.copyWith(cohabiting: true),
        ),
        isNull,
      );
      expect(
        follow(
          const EventCastSlot(cohabiting: true),
          (r) => r.copyWith(cohabiting: true),
        ),
        isNotNull,
      );
    });

    test('of a birth come when the child is old enough', () {
      final GameEvent school = buildEvent(
        id: 'school',
        cast: const {
          'child': EventCastSlot(
            relationshipTypeIds: ['child'],
            minAge: 6,
            maxAge: 7,
          ),
        },
        conditions: const EventTriggerConditions(
          requiredUnlockEventId: 'school',
        ),
      );
      final LifeState born = _resolve(
        buildEvent(
          consequences: const EventConsequences(
            newPeople: {
              'child': EventNewPerson(relationshipTypeId: 'child', age: 0),
            },
            unlockEventId: 'school',
          ),
        ),
        buildLifeState(
          age: 30,
          year: 30,
          people: [buildPerson('Older', type: 'child', age: 6, metAt: 30)],
        ),
      );
      final String babyId = born.eventUnlocks['school']!.castNpcIds['child']!;
      GameEvent? after(int years) => _trigger(
        school,
        born.copyWith(age: 30 + years, currentYear: 30 + years),
      );
      expect(after(1), isNull);
      expect(after(5), isNull);
      expect(after(6)!.castNpcIds['child'], babyId);
      expect(after(7), isNotNull);
      expect(after(8), isNull);
    });

    test('never come if that person is gone', () {
      final LifeState later = unlocked
          .copyWith(currentYear: 11)
          .withUpdatedRelationship(friendId, (r) => r.ended());
      expect(_trigger(second(), later), isNull);
    });

    group('of a key unlocked twice', () {
      LifeState unlockWith(
        String name,
        LifeState state, {
        EventConsequences more = const EventConsequences(),
      }) => _resolve(
        buildEvent(
          id: 'met_$name',
          cast: {'friend': kFriendSlot},
          consequences: more.copyWith(unlockEventId: 'dating'),
        ).copyWith(castNpcIds: {'friend': 'npc_$name'}),
        state,
      );
      GameEvent scene(String id, {int years = 1}) => buildEvent(
        id: id,
        cast: const {'friend': EventCastSlot()},
        conditions: EventTriggerConditions(
          requiredUnlockEventId: 'dating',
          minYearsAfterUnlock: years,
        ),
      );
      final LifeState start = buildLifeState(
        year: 10,
        people: [buildPerson('Ana'), buildPerson('Leo')],
      );

      test('start again for the ones still waiting', () {
        final LifeState withAna = unlockWith(
          'Ana',
          start,
        ).copyWith(currentYear: 11);
        final GameEvent first = _trigger(scene('first'), withAna)!;
        expect(first.castNpcIds['friend'], 'npc_Ana');
        for (final LifeState before in [withAna, _resolve(first, withAna)]) {
          final LifeState withLeo = unlockWith('Leo', before);
          GameEvent? later(int year) => _trigger(
            scene('later', years: 3),
            withLeo.copyWith(currentYear: year, eventsTriggeredThisYear: 0),
          );
          expect(later(13), isNull);
          expect(later(14)!.castNpcIds['friend'], 'npc_Leo');
        }
        final LifeState again = unlockWith('Leo', _resolve(first, withAna));
        expect(
          _trigger(scene('first'), again.copyWith(currentYear: 20, eventsTriggeredThisYear: 0)),
          isNull,
        );
      });

      test('come back with someone new when the first one is gone', () {
        for (final EventConsequences gone in const [
          EventConsequences(castDeaths: ['friend']),
          EventConsequences(relationshipEnds: ['friend']),
        ]) {
          final LifeState alone = unlockWith('Ana', start, more: gone);
          expect(alone.eventUnlocks['dating']!.castNpcIds, isEmpty);
          expect(
            _trigger(scene('first'), alone.copyWith(currentYear: 12)),
            isNull,
          );
          final LifeState withLeo = unlockWith(
            'Leo',
            alone.copyWith(currentYear: 12),
          );
          expect(
            _trigger(
              scene('first'),
              withLeo.copyWith(currentYear: 13),
            )!.castNpcIds['friend'],
            'npc_Leo',
          );
        }
      });

      test('load from a life saved with the old mark', () {
        expect(
          EventUnlock.fromJson({
            'year': 3,
            'castNpcIds': {'friend': 'npc_Ana'},
            'hasHappened': true,
          }),
          const EventUnlock(year: 3, castNpcIds: {'friend': 'npc_Ana'}),
        );
      });
    });
  });
}
