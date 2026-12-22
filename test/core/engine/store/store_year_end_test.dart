import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/engine/education_engine.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/rules/habit_rules.dart';
import 'package:alma/core/rules/trait_rules.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/simulation/habit_processor.dart';
import 'package:alma/core/simulation/relationship_processor.dart';
import 'package:alma/core/engine/health_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/engine/store/store_year_end.dart';
import 'package:alma/core/engine/time_engine.dart';
import 'package:alma/core/engine/work_engine.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/enums/section_type.dart';
import 'package:alma/core/models/health/condition_definition.dart';
import 'package:alma/core/models/health/condition_type.dart';
import 'package:alma/core/models/health/health_action.dart';
import 'package:alma/core/models/health/health_action_type.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/section.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/store_holding.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:alma/core/rules/education_country_config.dart';
import 'package:alma/core/rules/work_country_config.dart';

import '../../../helpers/store_fixtures.dart';

LifeState _working(LifeState state, {int performance = 50}) => state.copyWith(
  workState: WorkState(
    currentEmployments: [
      Employment(
        jobId: 'job',
        jobName: 'Job',
        type: JobType.fullTime,
        currentLevel: 1,
        startAge: 20,
        salary: 100,
        performance: performance,
      ),
    ],
  ),
);

LifeState _studying(LifeState state, {int performance = 50}) => state.copyWith(
  educationState: const EducationState(
    currentEnrollment: Enrollment(
      programId: 'p',
      level: EducationLevel.university,
      programName: 'Program',
      totalYears: 4,
    ),
  ),
  sections: [Section(type: SectionType.education, performance: performance)],
);

void main() {
  late StoreEngine engine;

  setUp(() => engine = testStoreEngine());

  ActionProcessor processorWithStore() {
    final SocialEngine social = SocialEngine();
    return ActionProcessor(
      timeEngine: TimeEngine(storeEngine: engine),
      healthEngine: HealthEngine()
        ..loadData(
          conditionDefinitions: const [
            ConditionDefinition(
              id: 'never',
              name: 'Never',
              type: ConditionType.physical,
              isChronic: false,
              severity: 1,
            ),
          ],
          symptoms: const [],
          healthActions: const [
            HealthAction(
              id: 'rest',
              name: 'Rest',
              description: 'Rest.',
              type: HealthActionType.general,
              timeCost: 1,
            ),
          ],
        ),
      eventEngine: EventEngine(probabilityEngine: ProbabilityEngine()),
      educationEngine: EducationEngine(),
      workEngine: WorkEngine()
        ..loadData(
          countryConfig: const WorkCountryConfig(countryCode: 'default'),
          jobs: const [],
          workActions: const [],
        ),
      socialEngine: social,
      traitRules: TraitRules(),
      relationshipProcessor: RelationshipProcessor(socialEngine: social),
      habitProcessor: HabitProcessor(habitRules: HabitRules()),
      storeEngine: engine,
    );
  }

  group('wear', () {
    test('an object counts at every year end it lasts, and then breaks', () {
      final ActionProcessor processor = processorWithStore();
      LifeState state = engine
          .buy(_working(testLife(money: 1500)), laptop)!
          .state;
      for (int yearsLeft = 5; yearsLeft > 0; yearsLeft--) {
        final StoreHolding owned = engine.holdings(state).byId('laptop')!;
        expect(owned.yearsLeft(state.currentYear), yearsLeft);
        expect(engine.sellValue(state, owned), 150 * yearsLeft);
        state = processor.processNextYear(state, SeededRandom(1));
      }
      expect(ownedIdsOf(state), isEmpty);
      expect(
        storeLogsOf(
          state,
        ).where((String line) => line.contains('work performance +3')),
        hasLength(5),
      );
      expect(storeLogsOf(state).last, 'Your laptop wore out after 5 years.');
    });

    test('the free days of the last year are given before it breaks', () {
      final LifeState state = processorWithStore().processNextYear(
        _working(testLife(money: 1000, owned: [car], boughtYear: 22)),
        SeededRandom(1),
      );
      final LifeState without = processorWithStore().processNextYear(
        _working(testLife()),
        SeededRandom(1),
      );
      expect(ownedIdsOf(state), isEmpty);
      expect(state.timeRemaining, without.timeRemaining + 8);
    });
  });

  group('yearly costs', () {
    test('are paid by the home first, then in the order bought', () {
      final LifeState state = endStoreYear(
        engine,
        testLife(money: 5700, home: flat, owned: [gym, car], boughtYear: 30),
      );
      // 5,700 − 5,000 of rent − 600 of gym: the car is sold after two years.
      expect(state.money, 100 + 8000);
      expect(ownedIdsOf(state), ['flat', 'gym']);
      expect(storeLogsOf(state).take(2), [
        r'You paid $5,600 in yearly costs.',
        r"You sold your car for $8,000 because you couldn't pay its "
            'yearly cost.',
      ]);
    });

    test('a lost rent sells the home objects and pays what comes after', () {
      final LifeState state = endStoreYear(
        engine,
        testLife(money: 200, home: flat, owned: [office, gym]),
      );
      expect(state.money, 200 + 500 - 600);
      expect(ownedIdsOf(state), ['gym']);
      expect(storeLogsOf(state).take(4), [
        r'You paid $600 in yearly costs.',
        "You couldn't pay the rent and had to leave your flat.",
        'With no space left for them, you sold your home objects for '
            r'$500: office.',
        'You went back to the family home.',
      ]);
    });

    test('an unpaid upkeep sells the home and an unpaid membership ends', () {
      final LifeState home = endStoreYear(engine, testLife(home: house));
      expect(home.money, 96900);
      expect(home.storeState.home, isNull);
      expect(
        storeLogsOf(home).first,
        "You couldn't pay the upkeep and had to sell your house for "
        r'$96,900.',
      );
      final LifeState member = endStoreYear(engine, testLife(owned: [gym]));
      expect(member.money, 0);
      expect(storeLogsOf(member), [
        "You couldn't pay for your gym, so it was cancelled.",
      ]);
    });

    test('never take money that is already below zero', () {
      final LifeState state = endStoreYear(
        engine,
        testLife(money: -50, owned: [gym]),
      );
      expect(state.money, -50);
    });
  });

  group('effects', () {
    test('add up within their caps', () {
      final LifeState state = testLife(owned: [laptop, tools]);
      expect(engine.workPerformanceBonus(state), 12);
    });

    test('of the same exclusive group only count the strongest', () {
      final LifeState state = testLife(owned: [gym, weights, kitchen]);
      final HealthState health = state.healthState!;
      final LifeState after = engine.finishYearEnd(
        state,
        StoreYearEnd(state: state),
        health.copyWith(physicalHealth: 60, mentalHealth: 40),
      );
      // 30% of the 10 lost comes back; what was gained is untouched.
      expect(after.healthState!.physicalHealth, closeTo(53, 1e-9));
      expect(after.healthState!.mentalHealth, 50);
      expect(storeLogsOf(after), [
        'What you own made a difference this year: health declines 30% slower.',
      ]);
      expect(engine.slowerDeclineRival(state, gym), weights);
      expect(engine.slowerDeclineRival(state, kitchen), isNull);
    });

    test('with an age limit stop after it', () {
      expect(
        engine.studyPerformanceBonus(testLife(age: 11, owned: [books])),
        2,
      );
      expect(
        engine.studyPerformanceBonus(testLife(age: 12, owned: [books])),
        0,
      );
    });

    test('change health once and are summed up in one line', () {
      final LifeState state = endStoreYear(
        engine,
        _working(
          testLife(money: 9000, home: flat, owned: [gym, laptop, books]),
        ),
      );
      expect(state.healthState!.physicalHealth, 51);
      expect(state.healthState!.stress, 48);
      expect(
        storeLogsOf(state).last,
        'What you own made a difference this year: work performance +3, '
        'physical health +1, stress −2.',
      );
    });

    test('that change nothing are not in the summary', () {
      final LifeState calm = testLife(money: 9000, home: flat, owned: [laptop]);
      final LifeState state = endStoreYear(
        engine,
        calm.copyWith(healthState: calm.healthState!.copyWith(stress: 0)),
      );
      expect(
        storeLogsOf(state).last,
        'What you own made no difference this year.',
      );
    });

    test('nothing owned, nothing logged', () {
      final LifeState state = testLife(money: 100);
      expect(endStoreYear(engine, state), state);
    });
  });

  test('the year of the store ends before the salary comes in', () {
    final LifeState state = processorWithStore().processNextYear(
      _working(testLife(money: 599, owned: [gym])),
      SeededRandom(1),
    );
    expect(ownedIdsOf(state), isEmpty);
    expect(state.money, 599 + 100);
  });

  group('effects in the other engines', () {
    test('work performance saves a job without changing what is stored', () {
      final WorkEngine work = WorkEngine(storeEngine: engine)
        ..loadData(
          countryConfig: const WorkCountryConfig(
            countryCode: 'default',
            fireBaseChance: 0,
            fireChanceScaling: 0,
          ),
          jobs: const [],
          workActions: const [],
        );
      List<Employment> jobsAfter(List<StoreItem> owned) => work
          .processYearEnd(
            _working(testLife(owned: owned), performance: 0),
            SeededRandom(1),
          )
          .workState!
          .currentEmployments;
      expect(jobsAfter([]), isEmpty);
      expect(jobsAfter([laptop]).single.performance, 0);
    });

    test('study performance counts for the grade of the year', () {
      final EducationEngine education = EducationEngine(storeEngine: engine)
        ..loadData(
          countryConfig: const EducationCountryConfig(
            countryCode: 'default',
            levels: [
              EducationLevelConfig(
                level: EducationLevel.university,
                isCompulsory: false,
                autoStart: false,
                defaultDuration: 4,
                passThreshold: 50,
              ),
            ],
          ),
          programs: const [],
          educationActions: const [],
        );
      int yearAfter(List<StoreItem> owned) => education
          .processYearEnd(
            _studying(testLife(age: 10, owned: owned), performance: 48),
            SeededRandom(1),
          )
          .educationState!
          .currentEnrollment!
          .yearInProgram;
      expect(yearAfter([]), 1);
      expect(yearAfter([books]), 2);
    });

    test('free days are added to the next year', () {
      final TimeEngine time = TimeEngine(storeEngine: engine);
      final LifeState without = time.startNewYear(_working(testLife()));
      final LifeState withCar = time.startNewYear(
        _working(testLife(owned: [car])),
      );
      expect(withCar.timeRemaining - without.timeRemaining, 8);
    });

    test('part of all the health lost in the year is given back', () {
      final ActionProcessor processor = processorWithStore();
      HealthState yearAfter(LifeState life) =>
          processor.processNextYear(life, SeededRandom(1)).healthState!;
      final HealthState without = yearAfter(_working(testLife()));
      final HealthState withKitchen = yearAfter(
        _working(testLife(owned: [kitchen])),
      );
      // Most of what is lost comes from the job, not from age.
      expect(50 - without.physicalHealth, greaterThan(1));
      expect(50 - without.mentalHealth, greaterThan(1));
      expect(
        50 - withKitchen.physicalHealth,
        closeTo((50 - without.physicalHealth) * 0.9, 1e-9),
      );
      expect(
        50 - withKitchen.mentalHealth,
        closeTo((50 - without.mentalHealth) * 0.9, 1e-9),
      );
      expect(withKitchen.stress, without.stress);
    });
  });
}
