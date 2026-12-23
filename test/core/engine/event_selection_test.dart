import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/enums/section_type.dart';
import 'package:alma/core/models/enums/trait_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/section.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

EventEngine _engineWith(List<GameEvent> events, {double eventChance = 1}) =>
    EventEngine(
      probabilityEngine: ProbabilityEngine(), socialEngine: buildSocialEngine(),
      eventChance: eventChance,
    )..loadEvents(events);

String? _pick(
  EventEngine engine,
  LifeState state, {
  int seed = 1,
  String? lastActionId,
  EventTriggerPhase phase = EventTriggerPhase.afterAction,
}) => engine
    .checkTriggers(
      state,
      SeededRandom(seed),
      lastActionId: lastActionId,
      triggerPhaseFilter: phase,
    )
    .pendingEvent
    ?.id;

/// Whether an event with [conditions] can happen in [state].
bool _canHappen(
  EventTriggerConditions conditions,
  LifeState state, {
  String? lastActionId,
}) =>
    _pick(
      _engineWith([buildEvent(conditions: conditions)]),
      state,
      lastActionId: lastActionId,
    ) !=
    null;

void main() {
  test('the gate applies after an action, not at the year end', () {
    final EventEngine engine = _engineWith([
      buildEvent(id: 'after_action'),
      buildEvent(
        id: 'year_end',
        conditions: const EventTriggerConditions(
          triggerPhase: EventTriggerPhase.yearEnd,
        ),
      ),
    ], eventChance: 0.3);
    final LifeState state = buildLifeState();
    int afterAction = 0;
    int yearEnd = 0;
    for (int seed = 0; seed < 1000; seed++) {
      if (_pick(engine, state, seed: seed) != null) afterAction++;
      if (_pick(
            engine,
            state,
            seed: seed,
            phase: EventTriggerPhase.yearEnd,
          ) !=
          null) {
        yearEnd++;
      }
    }
    expect(afterAction, closeTo(300, 60));
    expect(yearEnd, 1000);
  });

  test('two actions of the same year do not share their luck', () {
    final EventEngine engine = _engineWith([buildEvent()], eventChance: 0.5);
    final LifeState state = buildLifeState();
    int different = 0;
    for (int seed = 0; seed < 200; seed++) {
      final String? first = _pick(engine, state, seed: seed);
      final String? second = _pick(
        engine,
        state.copyWith(timeRemaining: state.timeRemaining - 10),
        seed: seed,
      );
      if (first != second) different++;
    }
    expect(different, closeTo(100, 35));
  });

  test('the order is shuffled by the seed, not taken from the file', () {
    final EventEngine engine = _engineWith([
      for (final String id in ['a', 'b', 'c']) buildEvent(id: id),
    ]);
    final LifeState state = buildLifeState();
    final List<String?> picks = [
      for (int seed = 0; seed < 300; seed++) _pick(engine, state, seed: seed),
    ];
    for (final String id in ['a', 'b', 'c']) {
      expect(picks.where((String? p) => p == id).length, closeTo(100, 35));
    }
    expect(picks, [
      for (int seed = 0; seed < 300; seed++) _pick(engine, state, seed: seed),
    ]);
  });

  test('a due follow-up goes before every other event', () {
    final EventEngine engine = _engineWith([
      for (int i = 0; i < 20; i++) buildEvent(id: 'other_$i'),
      buildEvent(
        id: 'follow_up',
        conditions: const EventTriggerConditions(
          requiredUnlockEventId: 'follow_up',
        ),
      ),
    ]);
    final LifeState state = buildLifeState().copyWith(
      unlockedEventIds: ['follow_up'],
    );
    for (int seed = 0; seed < 20; seed++) {
      expect(_pick(engine, state, seed: seed), 'follow_up');
    }
  });

  test('at the turn of the year, health goes before the stories', () {
    const EventTriggerConditions yearEnd = EventTriggerConditions(
      triggerPhase: EventTriggerPhase.yearEnd,
    );
    final EventEngine engine = _engineWith([
      buildEvent(
        id: 'follow_up',
        conditions: yearEnd.copyWith(requiredUnlockEventId: 'follow_up'),
      ),
      buildEvent(id: 'flu', conditions: yearEnd),
      buildEvent(id: 'stroke', conditions: yearEnd),
    ])..loadHealthEventIds({'flu', 'stroke'});
    final LifeState state = buildLifeState().copyWith(
      unlockedEventIds: ['follow_up'],
    );
    expect(
      {
        for (int seed = 0; seed < 30; seed++)
          _pick(engine, state, seed: seed, phase: EventTriggerPhase.yearEnd),
      },
      {'flu', 'stroke'},
    );
  });

  test('a relationship the player has can rule an event out', () {
    const EventTriggerConditions single = EventTriggerConditions(
      forbiddenRelationshipTypeIds: ['boyfriend_girlfriend', 'spouse'],
    );
    bool isSingle(List<Relationship> people) =>
        _canHappen(single, buildLifeState(people: people));
    final Relationship spouse = buildPerson('Ana', type: 'spouse');
    expect(isSingle([]), isTrue);
    expect(isSingle([buildPerson('Leo')]), isTrue);
    expect(isSingle([buildPerson('Leo'), spouse]), isFalse);
    expect(isSingle([spouse.ended()]), isTrue);
    expect(isSingle([spouse.changedToType('ex')]), isTrue);
    expect(
      isSingle([spouse.copyWith(npc: spouse.npc.copyWith(isAlive: false))]),
      isTrue,
    );
  });

  test('work events need a job, or one of their jobs', () {
    const EventTriggerConditions anyJob = EventTriggerConditions(
      requiresEmployment: true,
    );
    const EventTriggerConditions doctor = EventTriggerConditions(
      requiredJobIds: ['job_doctor'],
    );
    final LifeState unemployed = buildLifeState();
    final LifeState waiter = unemployed.copyWith(
      workState: const WorkState(
        currentEmployments: [
          Employment(
            jobId: 'job_waiter',
            jobName: 'Waiter',
            type: JobType.fullTime,
            startAge: 20,
            salary: 1,
          ),
        ],
      ),
    );
    expect(_canHappen(anyJob, unemployed), isFalse);
    expect(_canHappen(anyJob, waiter), isTrue);
    expect(_canHappen(doctor, waiter), isFalse);
  });

  test('casual work counts as one of the jobs, in the year it is done', () {
    const EventTriggerConditions dogWalker = EventTriggerConditions(
      requiresEmployment: true,
      requiredJobIds: ['job_dog_walking'],
    );
    LifeState doneThisYear(List<String> jobIds) => buildLifeState().copyWith(
      workState: WorkState(completedCasualJobIdsThisYear: jobIds),
    );
    expect(_canHappen(dogWalker, doneThisYear(['job_dog_walking'])), isTrue);
    expect(_canHappen(dogWalker, doneThisYear(['job_freelance'])), isFalse);
    expect(_canHappen(dogWalker, doneThisYear([])), isFalse);
  });

  test('student events need an enrollment, or one of their programs', () {
    const EventTriggerConditions anyProgram = EventTriggerConditions(
      requiresEnrollment: true,
    );
    const EventTriggerConditions medicine = EventTriggerConditions(
      requiredProgramIds: ['uni_medicine'],
    );
    final LifeState notStudying = buildLifeState();
    final LifeState lawStudent = notStudying.copyWith(
      educationState: const EducationState(
        currentEnrollment: Enrollment(
          programId: 'uni_law',
          level: EducationLevel.university,
          programName: 'Law',
          totalYears: 4,
        ),
      ),
    );
    expect(_canHappen(anyProgram, notStudying), isFalse);
    expect(_canHappen(anyProgram, lawStudent), isTrue);
    expect(_canHappen(medicine, lawStudent), isFalse);
  });

  test('section performance counts, and for work it is the best job', () {
    const EventTriggerConditions goodStudent = EventTriggerConditions(
      requiredSection: SectionType.education,
      minSectionPerformance: 70,
    );
    const EventTriggerConditions goodWorker = EventTriggerConditions(
      requiredSection: SectionType.work,
      minSectionPerformance: 70,
    );
    LifeState withPerformance(int performance) => buildLifeState().copyWith(
      sections: [
        Section(type: SectionType.education, performance: performance),
        const Section(type: SectionType.work, performance: 100),
      ],
      workState: WorkState(
        currentEmployments: [
          Employment(
            jobId: 'job_waiter',
            jobName: 'Waiter',
            type: JobType.fullTime,
            startAge: 20,
            salary: 1,
            performance: performance,
          ),
        ],
      ),
    );
    for (final conditions in [goodStudent, goodWorker]) {
      expect(_canHappen(conditions, withPerformance(69)), isFalse);
      expect(_canHappen(conditions, withPerformance(70)), isTrue);
    }
    expect(_canHappen(goodWorker, buildLifeState()), isFalse);
  });

  test('an event that follows an action only comes right after it', () {
    const EventTriggerConditions afterHomework = EventTriggerConditions(
      triggerAfterActionIds: ['do_homework'],
    );
    final LifeState state = buildLifeState();
    expect(
      _canHappen(afterHomework, state, lastActionId: 'do_homework'),
      isTrue,
    );
    expect(_canHappen(afterHomework, state, lastActionId: 'sleep'), isFalse);
    expect(_canHappen(afterHomework, state), isFalse);
  });

  test('age and health limits include their ends', () {
    const EventTriggerConditions adult = EventTriggerConditions(
      minAge: 18,
      maxAge: 30,
    );
    for (final (int age, bool expected) in [
      (17, false),
      (18, true),
      (30, true),
      (31, false),
    ]) {
      expect(_canHappen(adult, buildLifeState(age: age)), expected);
    }
    const EventTriggerConditions healthy = EventTriggerConditions(
      minHealth: 40,
    );
    final LifeState state = buildLifeState();
    expect(_canHappen(healthy, state.copyWith(health: 39)), isFalse);
    expect(_canHappen(healthy, state.copyWith(health: 40)), isTrue);
  });

  test('traits can be needed or rule an event out', () {
    const EventTriggerConditions needsBrave = EventTriggerConditions(
      requiredTraits: [TraitType.brave],
    );
    const EventTriggerConditions notBrave = EventTriggerConditions(
      forbiddenTraits: [TraitType.brave],
    );
    final LifeState plain = buildLifeState();
    final LifeState brave = plain.copyWith(traits: [TraitType.brave]);
    expect(_canHappen(needsBrave, plain), isFalse);
    expect(_canHappen(needsBrave, brave), isTrue);
    expect(_canHappen(notBrave, plain), isTrue);
    expect(_canHappen(notBrave, brave), isFalse);
  });

  test('no more than three events a year, and one at a time', () {
    const EventTriggerConditions any = EventTriggerConditions();
    final LifeState state = buildLifeState();
    expect(_canHappen(any, state.copyWith(eventsTriggeredThisYear: 2)), isTrue);
    expect(
      _canHappen(any, state.copyWith(eventsTriggeredThisYear: 3)),
      isFalse,
    );
    final LifeState waiting = state.copyWith(
      pendingEvent: buildEvent(id: 'waiting'),
    );
    for (final EventTriggerPhase phase in EventTriggerPhase.values) {
      final EventEngine engine = _engineWith([
        buildEvent(
          id: 'other',
          conditions: EventTriggerConditions(triggerPhase: phase),
        ),
      ]);
      expect(_pick(engine, state, phase: phase), 'other');
      expect(_pick(engine, waiting, phase: phase), 'waiting');
    }
  });

  test('impulsive or sick people get into more events, calm ones into fewer', () {
    final EventEngine engine = _engineWith([
      buildEvent(conditions: const EventTriggerConditions(baseChance: 0.5)),
    ]);
    int count(LifeState state) => [
      for (int seed = 0; seed < 2000; seed++) _pick(engine, state, seed: seed),
    ].nonNulls.length;
    final LifeState state = buildLifeState();
    expect(count(state), closeTo(1000, 70));
    expect(
      count(state.copyWith(traits: [TraitType.impulsive])),
      closeTo(1200, 70),
    );
    expect(count(state.copyWith(traits: [TraitType.calm])), closeTo(800, 70));
    expect(count(state.copyWith(health: 40)), closeTo(1100, 70));
    expect(count(state.copyWith(health: 10)), closeTo(1300, 70));
  });
}
