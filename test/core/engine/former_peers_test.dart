import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

Employment _job(String id, {int startAge = 25}) => Employment(
  jobId: id,
  jobName: id,
  type: JobType.partTime,
  startAge: startAge,
  salary: 1,
);

LifeState _working(LifeState state, List<Employment> jobs) =>
    state.copyWith(workState: WorkState(currentEmployments: jobs));

LifeState _studying(LifeState state, {int year = 1, int repeats = 0}) =>
    state.copyWith(
      educationState: EducationState(
        currentEnrollment: Enrollment(
          programId: 'uni_law',
          level: EducationLevel.university,
          programName: 'Law',
          totalYears: 4,
          yearInProgram: year,
          repeatsInLevel: repeats,
        ),
      ),
    );

void main() {
  final SocialEngine engine = buildSocialEngine();
  final SeededRandom rng = SeededRandom(5);

  List<String> typesIn(LifeState state) => [
    for (final Relationship r in state.knownRelationships) r.displayTypeId,
  ];
  List<String> typesAfter(LifeState state, {bool leftSchool = false}) =>
      typesIn(engine.partWithFormerPeers(state, rng, leftSchool: leftSchool));

  test('the people of the job the player left become acquaintances', () {
    final Employment cafe = _job('cafe');
    final Employment library = _job('library');
    LifeState state = _working(buildLifeState(), [cafe]);
    (state, _) = engine.meetPerson(state, 'boss', rng);
    state = _working(state, [cafe, library]);
    (state, _) = engine.meetPerson(state, 'colleague', rng);

    expect(typesAfter(state), ['boss', 'colleague']);
    expect(typesAfter(_working(state, [library])), [
      'acquaintance',
      'colleague',
    ]);
    expect(typesAfter(_working(state, [])), ['acquaintance', 'acquaintance']);
  });

  test('classmates go with their school, also from one to the next', () {
    LifeState state = _studying(buildLifeState());
    (state, _) = engine.meetPerson(state, 'classmate', rng);
    expect(typesAfter(state), ['classmate']);
    expect(typesAfter(state, leftSchool: true), ['acquaintance']);
    expect(typesAfter(state.copyWith(educationState: null)), ['acquaintance']);
  });

  test('friends, partners and family stay what they are', () {
    final List<String> types = ['friend', 'spouse', 'ex', 'mother'];
    final LifeState state = buildLifeState(
      people: [for (final String type in types) buildPerson(type, type: type)],
    );
    expect(typesAfter(state, leftSchool: true), types);
  });

  test('people saved without a job are told apart by when they met', () {
    final LifeState state = buildLifeState(
      age: 40,
      people: [
        buildPerson('Old', type: 'boss', metAt: 22),
        buildPerson('New', type: 'boss', metAt: 35),
      ],
    );
    expect(typesAfter(_working(state, [_job('cafe', startAge: 30)])), [
      'acquaintance',
      'boss',
    ]);
  });

  test('a classmate met before the current school is from an earlier one', () {
    // In the third year, after repeating one: they started at 20.
    final LifeState state = _studying(
      buildLifeState(
        age: 23,
        people: [
          for (final int? metAt in [7, 18, 19, 20, null])
            buildPerson('Met at $metAt', type: 'classmate', metAt: metAt),
        ],
      ),
      year: 3,
      repeats: 1,
    );
    // At 19 they may have met as the year turned, already in the new school.
    expect(typesAfter(state), [
      'acquaintance',
      'acquaintance',
      'classmate',
      'classmate',
      'classmate',
    ]);
  });

  test('a former colleague gets things to do as an acquaintance', () {
    LifeState state = _working(buildLifeState(), [_job('cafe')]);
    (state, _) = engine.meetPerson(state, 'colleague', rng);
    state = engine.partWithFormerPeers(_working(state, []), rng);
    final Relationship former = state.knownRelationships.single;
    final List<GameAction> actions = engine.pickYearlyActionsForNpc(
      former,
      state,
      rng,
    );
    expect(actions, isNotEmpty);
    for (final GameAction action in actions) {
      expect(action.relationshipTypeIds, contains('acquaintance'));
    }
  });
}
