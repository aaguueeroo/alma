import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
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
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/asset_files.dart';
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
      final GameEvent event = _eventBringing('cousin', minAge: 22, maxAge: 24);
      final Set<String> ids = {};
      for (int seed = 0; seed < 20; seed++) {
        final LifeState state = _trigger(event, buildLifeState(), seed: seed);
        final Relationship cousin = state.knownRelationships.single;
        ids.add(cousin.npc.id);
        expect(cousin.displayTypeId, 'cousin');
        expect(cousin.ageWhenPlayerIs(state.age), inInclusiveRange(22, 24));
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
      expect(state.logs.single.message, 'You met {npc:$id:name}, a new acquaintance.');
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

      final LifeState working = buildLifeState(age: 16).copyWith(
        workState: const WorkState(
          currentEmployments: [
            Employment(
              jobId: 'job_waiter',
              jobName: 'Waiter',
              type: JobType.fullTime,
              startAge: 16,
              salary: 1,
            ),
          ],
        ),
      );
      for (final String type in ['colleague', 'boss']) {
        for (int seed = 0; seed < 30; seed++) {
          final LifeState after = _trigger(
            _eventBringing(type),
            working,
            seed: seed,
          );
          final Relationship person = after.knownRelationships.single;
          expect(person.displayTypeId, type);
          expect(person.ageWhenPlayerIs(16), greaterThanOrEqualTo(16));
        }
      }

      const EventCastSlot grandparent = EventCastSlot(
        relationshipTypeIds: ['grandparent'],
        createIfMissing: true,
      );
      final GameEvent both = buildEvent(
        cast: {'one': grandparent, 'other': grandparent},
      );
      expect(_trigger(both, withDeadGrandparents(3)).pendingEvent, isNull);
      expect(
        _trigger(both, withDeadGrandparents(2)).knownRelationships,
        hasLength(4),
      );
    });

    test('brings nobody who would not fit in it', () {
      bool happens(EventCastSlot slot, {int age = 70}) =>
          _trigger(
            buildEvent(cast: {'x': slot.copyWith(createIfMissing: true)}),
            buildLifeState(age: age),
          ).pendingEvent !=
          null;
      const EventCastSlot cousin = EventCastSlot(
        relationshipTypeIds: ['cousin'],
      );
      expect(happens(cousin), isTrue);
      expect(happens(cousin.copyWith(minValue: 51)), isFalse);
      expect(happens(cousin.copyWith(maxValue: 49)), isFalse);
      const EventCastSlot grandparent = EventCastSlot(
        relationshipTypeIds: ['grandparent'],
        maxAge: 90,
      );
      expect(happens(grandparent, age: 70), isFalse);
      expect(happens(grandparent, age: 45), isTrue);
    });

    test('brings nobody when the people in the life can fill every slot', () {
      final GameEvent event = buildEvent(
        cast: const {
          'elder': EventCastSlot(
            relationshipTypeIds: ['uncle_aunt', 'grandparent'],
          ),
          'granny': EventCastSlot(
            relationshipTypeIds: ['grandparent'],
            createIfMissing: true,
          ),
        },
      );
      final LifeState life = buildLifeState(
        people: [
          buildPerson('Uncle', type: 'uncle_aunt'),
          buildPerson('Granny', type: 'grandparent'),
        ],
      );
      for (int seed = 0; seed < 30; seed++) {
        final LifeState after = _trigger(event, life, seed: seed);
        expect(after.knownRelationships, life.knownRelationships);
        expect(after.pendingEvent!.castNpcIds, {
          'elder': 'npc_Uncle',
          'granny': 'npc_Granny',
        });
      }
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

  test('someone from work comes from the job the event is about', () {
    final GameEvent shipped = readEventContent().life.firstWhere(
      (GameEvent e) => e.id == 'credit_sharing',
    );
    final GameEvent creditSharing = shipped.copyWith(
      triggerConditions: shipped.triggerConditions.copyWith(baseChance: 1),
    );
    final GameEvent hiring = buildEvent(
      conditions: creditSharing.triggerConditions,
      consequences: const EventConsequences(
        newPeople: {'x': EventNewPerson(relationshipTypeId: 'boss')},
      ),
    );
    LifeState working(List<String> jobIds) => buildLifeState(age: 30).copyWith(
      workState: WorkState(
        currentEmployments: [
          for (final String id in jobIds)
            Employment(
              jobId: id,
              jobName: id,
              type: JobType.partTime,
              startAge: 25,
              salary: 1,
            ),
        ],
      ),
    );
    const String office = 'job_office_assistant';
    const String bar = 'job_bartender';
    String? jobOfWhoComes(GameEvent event, LifeState state) =>
        _trigger(event, state).knownRelationships.single.npc.jobId;

    expect(jobOfWhoComes(creditSharing, working([office, bar])), office);
    expect(jobOfWhoComes(_eventBringing('boss'), working([office, bar])), bar);
    final LifeState hired = _engine
        .resolveEvent(working([office, bar]), hiring, 0, SeededRandom(1))
        .$1;
    expect(hired.knownRelationships.single.npc.jobId, office);
  });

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

  test('meeting someone through an outcome is told once, by the outcome', () {
    final GameEvent event = buildEvent(
      outcomes: const [
        EventOutcome(
          resultDialogText: 'You talk to {stranger}.',
          logMessage: 'You met {stranger} at the station.',
          consequences: EventConsequences(
            newPeople: {
              'stranger': EventNewPerson(relationshipTypeId: 'acquaintance'),
            },
          ),
        ),
      ],
    );
    final LifeState before = _trigger(event, buildLifeState());
    final LifeState after = _engine
        .resolveEvent(before, before.pendingEvent!, 0, SeededRandom(1))
        .$1;
    final String name = after.knownRelationships.single.npc.firstName;
    expect(after.logs.single.message, 'You met $name at the station.');
  });

  test('nobody from work is under 16, however they come', () {
    final SocialEngine social = buildSocialEngine();
    final LifeState teen = buildLifeState(age: 16);
    for (final String type in ['colleague', 'boss', 'work_spouse']) {
      final GameEvent hired = buildEvent(
        consequences: EventConsequences(
          newPeople: {'x': EventNewPerson(relationshipTypeId: type)},
        ),
      );
      for (int seed = 0; seed < 50; seed++) {
        final LifeState after = _engine
            .resolveEvent(teen, hired, 0, SeededRandom(seed))
            .$1;
        expect(after.knownRelationships.single.npc.age, greaterThan(15));
      }
    }
    for (int seed = 0; seed < 50; seed++) {
      final LifeState after = social.meetNewNpc(
        teen,
        'work',
        SeededRandom(seed),
      );
      expect(after.knownRelationships.single.npc.age, greaterThan(15));
    }
  });
}
