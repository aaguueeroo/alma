import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

final EventEngine _engine = EventEngine(
  probabilityEngine: ProbabilityEngine(),
  socialEngine: buildSocialEngine(),
  eventChance: 1,
);

LifeState _trigger(GameEvent event, LifeState state, {int seed = 1}) {
  _engine.loadEvents([event]);
  return _engine.checkTriggers(state, SeededRandom(seed));
}

GameEvent _eventBringing(String type, {int? minAge, int? maxAge}) => buildEvent(
  description: 'Your {person_role} {person} calls.',
  cast: {
    'person': EventCastSlot(
      relationshipTypeIds: [type],
      minAge: minAge,
      maxAge: maxAge,
      createIfMissing: true,
    ),
  },
);

void main() {
  group('a slot that can bring someone', () {
    test('brings family in silence, of the age it asks for', () {
      final GameEvent event = _eventBringing('cousin', minAge: 40, maxAge: 42);
      final Set<String> ids = {};
      for (int seed = 0; seed < 20; seed++) {
        final LifeState state = _trigger(event, buildLifeState(), seed: seed);
        final Relationship cousin = state.knownRelationships.single;
        ids.add(cousin.npc.id);
        expect(cousin.displayTypeId, 'cousin');
        expect(cousin.ageWhenPlayerIs(state.age), inInclusiveRange(40, 42));
        expect(state.pendingEvent!.castNpcIds, {'person': cousin.npc.id});
        expect(
          state.pendingEvent!.description,
          'Your cousin ${cousin.npc.firstName} calls.',
        );
        expect(state.logs, isEmpty);
        expect(_trigger(event, buildLifeState(), seed: seed), state);
      }
      expect(ids, hasLength(20));
    });

    test('says that the player met anyone else', () {
      final LifeState state = _trigger(
        _eventBringing('acquaintance'),
        buildLifeState(),
      );
      final String id = state.knownRelationships.single.npc.id;
      expect(state.logs.single.message, startsWith('You met {npc:$id}'));
    });

    test('prefers someone who is already in the life', () {
      final LifeState state = _trigger(
        _eventBringing('cousin'),
        buildLifeState(people: [buildPerson('Ana', type: 'cousin')]),
      );
      expect(state.pendingEvent!.castNpcIds['person'], 'npc_Ana');
      expect(state.knownRelationships, hasLength(1));
    });

    test('brings nobody while the event does not happen', () {
      final GameEvent event = _eventBringing('cousin');
      final GameEvent unlucky = event.copyWith(
        triggerConditions: const EventTriggerConditions(baseChance: 0),
      );
      final LifeState state = buildLifeState();
      expect(_trigger(unlucky, state), state);
    });

    test('brings only the people the life has room for', () {
      bool happens(String type, LifeState state) =>
          _trigger(_eventBringing(type), state).pendingEvent != null;
      final LifeState life = buildLifeState();
      expect(happens('friend', life), isFalse);
      expect(happens('colleague', life), isFalse);
      expect(happens('classmate', life), isFalse);
      final LifeState studying = life.copyWith(
        educationState: const EducationState(
          currentEnrollment: Enrollment(
            programId: 'uni_law',
            level: EducationLevel.university,
            programName: 'Law',
            totalYears: 4,
          ),
        ),
      );
      expect(happens('classmate', studying), isTrue);

      LifeState withDeadGrandparents(int count) => buildLifeState(
        people: [
          for (int i = 0; i < count; i++)
            buildPerson('G$i', type: 'grandparent').ended(),
        ],
      );
      expect(happens('grandparent', withDeadGrandparents(3)), isTrue);
      expect(happens('grandparent', withDeadGrandparents(4)), isFalse);
    });
  });

  test(
    'a person an outcome brings is in its texts, the log and the follow-up',
    () {
      final GameEvent birth = buildEvent(
        outcomes: const [
          EventOutcome(
            resultDialogText: 'You held {baby}.',
            logMessage: 'Your {baby_role} {baby} was born.',
            consequences: EventConsequences(
              newPeople: {
                'baby': EventNewPerson(relationshipTypeId: 'child', age: 0),
              },
              unlockEventId: 'first_steps',
            ),
          ),
        ],
      );
      final GameEvent firstSteps = buildEvent(
        id: 'first_steps',
        description: '{baby} walks.',
        cast: const {'baby': EventCastSlot()},
        conditions: const EventTriggerConditions(
          requiredUnlockEventId: 'first_steps',
        ),
      );
      final LifeState before = _trigger(birth, buildLifeState());
      final (LifeState after, EventOutcome outcome) = _engine.resolveEvent(
        before,
        before.pendingEvent!,
        0,
        SeededRandom(1),
      );
      final Relationship baby = after.knownRelationships.single;
      final String name = baby.npc.firstName;
      final String role = switch (baby.npc.gender) {
        Gender.male => 'son',
        Gender.female => 'daughter',
        _ => 'child',
      };
      expect(baby.displayTypeId, 'child');
      expect(baby.ageWhenPlayerIs(after.age + 3), 3);
      expect(outcome.resultDialogText, 'You held $name.');
      expect(after.logs.single.message, 'Your $role $name was born.');
      expect(after.logs.single.tags, contains('npc:${baby.npc.id}'));

      final LifeState nextYear = _trigger(
        firstSteps,
        after.copyWith(currentYear: after.currentYear + 1),
      );
      expect(nextYear.pendingEvent!.description, '$name walks.');
    },
  );

  test('people are called by first name and by what they are now', () {
    Relationship person(String type, Gender gender) {
      final Relationship r = buildPerson('Kim', type: type, gender: gender);
      return r.copyWith(
        npc: r.npc.copyWith(name: 'Kim Lee', alias: 'Sister'),
      );
    }

    String text(Relationship person) => _trigger(
      buildEvent(
        description: '{x_role} {x} and your {x_role}.',
        cast: {
          'x': EventCastSlot(relationshipTypeIds: [person.displayTypeId]),
        },
      ),
      buildLifeState(people: [person]),
    ).pendingEvent!.description;
    expect(
      text(person('sibling', Gender.female)),
      'Sister Kim and your sister.',
    );
    expect(
      text(person('sibling', Gender.other)),
      'Sibling Kim and your sibling.',
    );
    expect(
      text(person('spouse', Gender.male).changedToType('ex')),
      'Ex Kim and your ex.',
    );
  });
}
