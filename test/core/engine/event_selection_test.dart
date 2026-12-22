import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/enums/section_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/section.dart';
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
}
