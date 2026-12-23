import 'dart:convert';

import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/life_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/time_commitment.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/name_repository.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job_type.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/asset_files.dart';
import '../../helpers/event_fixtures.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/life_container.dart';
import '../../helpers/life_simulator.dart';

const String _ana = 'npc_Ana';

LifeState _stateOf(ProviderContainer container) =>
    container.read(lifeControllerProvider).currentLife!.state;

Future<LifeController> _open(ProviderContainer container, Life life) async {
  final LifeController controller = container.read(
    lifeControllerProvider.notifier,
  );
  await controller.loadLife(life);
  return controller;
}

String _typeOf(String name, LifeState state) => state.knownRelationships
    .firstWhere((Relationship r) => r.npc.name == name)
    .displayTypeId;

EducationState _enrolledIn(
  String programId,
  EducationLevel level, {
  int totalYears = 4,
  int year = 1,
}) => EducationState(
  currentEnrollment: Enrollment(
    programId: programId,
    level: level,
    programName: programId,
    totalYears: totalYears,
    yearInProgram: year,
  ),
);

Life _lifeWithAna() => buildLife(
  buildLifeState(age: 30, people: [buildPerson('Ana', type: 'fiance')]),
);

/// An event with Ana, already resolved.
Future<void> _live(
  ProviderContainer container,
  EventConsequences consequences,
) async {
  await container
      .read(debugControllerProvider)
      .debugTriggerEvent(
        buildEvent(
          cast: {'x': kFriendSlot.copyWith(relationshipTypeIds: ['fiance'])},
          consequences: consequences,
        ),
      );
  await container.read(lifeControllerProvider.notifier).resolveEvent(0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('someone who becomes something else still has four actions a year', () async {
    final FakeLifeRepository repository = FakeLifeRepository();
    final ProviderContainer container = buildLifeContainer(lives: repository);
    final LifeController controller = await _open(container, _lifeWithAna());
    final List<GameAction> asFiancee = controller.getNpcActions(_ana);
    expect(asFiancee, hasLength(4));
    await controller.performSocialAction(asFiancee.first, [_ana]);
    if (controller.hasPendingEvent) await controller.resolveEvent(0);
    // What the player does with several people takes none of her places.
    final List<GameAction> together = controller.getSocialGenericActions();
    for (final GameAction action in together.take(2)) {
      await controller.performSocialAction(action, [_ana]);
      if (controller.hasPendingEvent) await controller.resolveEvent(0);
    }
    expect(controller.getNpcActions(_ana), hasLength(3));

    await _live(
      container,
      const EventConsequences(relationshipTypeChanges: {'x': 'spouse'}),
    );
    List<String> ids(LifeController c) =>
        c.getNpcActions(_ana).map((GameAction a) => a.id).toList();
    final List<String> asSpouse = ids(controller);
    expect(asSpouse, hasLength(3));
    expect(asSpouse, isNot(contains(asFiancee.first.id)));

    final Life saved = repository.lives[kLifeId]!;
    final LifeController reopened = await _open(
      buildLifeContainer(),
      saved.copyWith(
        state: LifeState.fromJson(
          jsonDecode(jsonEncode(saved.state)) as Map<String, dynamic>,
        ),
      ),
    );
    expect(ids(reopened), asSpouse);

    await controller.performSocialAction(controller.getNpcActions(_ana).first, [
      _ana,
    ]);
    expect(ids(controller), asSpouse.skip(1));
  });

  for (final (String how, EventConsequences consequences) in [
    ('died', const EventConsequences(castDeaths: ['x'])),
    ('left', const EventConsequences(relationshipEnds: ['x'])),
  ]) {
    test('nothing can be done with someone who $how', () async {
      final ProviderContainer container = buildLifeContainer();
      final LifeController controller = await _open(container, _lifeWithAna());
      final GameAction action = controller.getNpcActions(_ana).first;
      await _live(container, consequences);

      expect(controller.getNpcActions(_ana), isEmpty);
      final LifeState before = _stateOf(container);
      expect(await controller.performSocialAction(action, [_ana]), isNull);
      expect(_stateOf(container), before);

      final (LifeState after, _) = controller.socialEngine.performSocialAction(
        before,
        action,
        [_ana],
        SeededRandom(1),
        seed: 1,
      );
      expect(after.knownRelationships, before.knownRelationships);
      expect(after.logs, before.logs);

      await controller.progressYear();
      final Relationship ana = _stateOf(container).knownRelationships
          .firstWhere((Relationship r) => r.npc.id == _ana);
      expect(ana.actionIdsThisYear, isEmpty);
    });
  }

  test('a boss is a boss only while the player keeps the job', () async {
    final FakeLifeRepository repository = FakeLifeRepository();
    final ProviderContainer container = buildLifeContainer(lives: repository);
    final LifeState jobless = buildLifeState(
      people: [buildPerson('Ana', type: 'boss', metAt: 25)],
    );
    final Life employed = buildLife(
      jobless.copyWith(
        workState: const WorkState(
          currentEmployments: [
            Employment(
              jobId: 'cafe',
              jobName: 'Cafe',
              type: JobType.partTime,
              startAge: 25,
              salary: 1,
            ),
          ],
        ),
      ),
    );
    final LifeController controller = await _open(container, employed);
    expect(_typeOf('Ana', _stateOf(container)), 'boss');
    await controller.quitJob('cafe');
    expect(_typeOf('Ana', _stateOf(container)), 'acquaintance');
    expect(_typeOf('Ana', repository.lives[kLifeId]!.state), 'acquaintance');

    // A life saved after leaving the job, before this rule.
    final ProviderContainer other = buildLifeContainer();
    await _open(other, buildLife(jobless));
    expect(_typeOf('Ana', _stateOf(other)), 'acquaintance');
  });

  test('a classmate is one only until the player drops out', () async {
    final FakeLifeRepository repository = FakeLifeRepository();
    final ProviderContainer container = buildLifeContainer(lives: repository);
    final LifeState studying = buildLifeState(
      people: [buildPerson('Ana', type: 'classmate', metAt: 25)],
    ).copyWith(educationState: _enrolledIn('uni_law', EducationLevel.university));
    final LifeController controller = await _open(
      container,
      buildLife(studying),
    );
    expect(_typeOf('Ana', _stateOf(container)), 'classmate');
    await controller.dropOut();
    expect(_typeOf('Ana', _stateOf(container)), 'acquaintance');
    expect(_typeOf('Ana', repository.lives[kLifeId]!.state), 'acquaintance');
  });

  test('at the turn of the year, the job and the school left take their people', () async {
    /// The people after a year that ends in the [year]th of three at preschool
    /// and with [performance] at the only job.
    Future<(String, String)> bossAndClassmateAfter({
      required int year,
      required int performance,
    }) async {
      final ProviderContainer container = buildLifeContainer(eventChance: 0);
      final LifeState state =
          buildLifeState(
            age: 5,
            people: [
              buildPerson('Boss', type: 'boss', metAt: 5),
              buildPerson('Classmate', type: 'classmate', metAt: 5),
            ],
          ).copyWith(
            educationState: _enrolledIn(
              'preschool_general',
              EducationLevel.preschool,
              totalYears: 3,
              year: year,
            ),
            workState: WorkState(
              currentEmployments: [
                Employment(
                  jobId: 'job_cashier',
                  jobName: 'Cashier',
                  type: JobType.partTime,
                  startAge: 5,
                  salary: 1,
                  performance: performance,
                ),
              ],
            ),
          );
      final LifeController controller = await _open(
        container,
        buildLife(state),
      );
      await controller.progressYear();
      final LifeState after = _stateOf(container);
      expect(after.age, 6);
      // Still at school, in the same one or already in the next.
      expect(after.educationState?.currentEnrollment, isNotNull);
      return (_typeOf('Boss', after), _typeOf('Classmate', after));
    }

    expect(
      await bossAndClassmateAfter(year: 3, performance: 0),
      ('acquaintance', 'acquaintance'),
    );
    expect(
      await bossAndClassmateAfter(year: 2, performance: 100),
      ('boss', 'classmate'),
    );
  });

  test('nothing else happens while an event waits', () async {
    final ProviderContainer container = buildLifeContainer();
    final LifeController controller = await _open(container, _lifeWithAna());
    final GameAction action = controller.getNpcActions(_ana).first;
    await container
        .read(debugControllerProvider)
        .debugTriggerEvent(buildEvent());
    final LifeState waiting = _stateOf(container);
    await controller.progressYear();
    await controller.performAction(action);
    await controller.performSocialAction(action, [_ana]);
    expect(_stateOf(container), waiting);

    await controller.resolveEvent(0);
    await controller.progressYear();
    expect(_stateOf(container).age, waiting.age + 1);
  });

  test('people are named from the country of the life', () async {
    final ProviderContainer container = buildLifeContainer();
    final LifeController controller = await _open(container, _lifeWithAna());
    final NameRepository japan = NameRepository.fromJson(
      readJsonMap('assets/data/social/names/japan.json'),
    );
    final List<String> firstNames = [
      ...japan.firstNames.male,
      ...japan.firstNames.female,
    ];
    for (int seed = 0; seed < 10; seed++) {
      final (_, Relationship person) = controller.socialEngine.meetPerson(
        _stateOf(container),
        'acquaintance',
        SeededRandom(seed),
      );
      expect(firstNames, contains(person.npc.firstName));
      expect(japan.lastNames, contains(person.npc.name.split(' ').last));
    }
  });

  test('a life from before people had a relationship type gets a mother of the '
      'right age', () async {
    for (int seed = 0; seed < 30; seed++) {
      final Map<String, dynamic> state =
          jsonDecode(jsonEncode(buildLifeState(age: 30)))
                as Map<String, dynamic>
            ..remove('socialState')
            ..['relationships'] = [
              for (final (String name, String role) in [
                ('Older Brother', 'sibling'),
                ('Mother', 'parent'),
                ('Little Sister', 'sibling'),
              ])
                {
                  'npc': {'id': name, 'name': name, 'role': role},
                  'value': 50,
                },
            ];
      final ProviderContainer container = buildLifeContainer();
      await _open(
        container,
        buildLife(LifeState.fromJson(state)).copyWith(seed: seed),
      );
      final Map<String, int> ageAtBirth = {
        for (final Relationship r in _stateOf(container).knownRelationships)
          r.npc.name: r.ageWhenPlayerIs(0)!,
      };
      final int mother = ageAtBirth['Mother']!;
      expect(mother, inInclusiveRange(20, 34));
      expect(ageAtBirth['Older Brother'], greaterThan(0));
      for (final String child in ['Older Brother', 'Little Sister']) {
        expect(mother - ageAtBirth[child]!, greaterThanOrEqualTo(16));
      }
    }
  });

  test('the app and the simulator play the same events', () async {
    final ProviderContainer container = buildLifeContainer();
    final LifeController controller = await _open(container, _lifeWithAna());
    final EventEngine simulated = LifeSimulator().events;
    expect(
      controller.eventEngine.getAllEvents(),
      unorderedEquals(simulated.getAllEvents()),
    );
    for (final EventEngine engine in [controller.eventEngine, simulated]) {
      expect(
        engine
            .getAllEvents()
            .map((GameEvent e) => e.id)
            .where(engine.isHealthEvent),
        unorderedEquals(readEventContent().health.map((GameEvent e) => e.id)),
      );
    }
  });

  test('the turn of the year does not repeat the luck of an action', () async {
    final ProviderContainer container = buildLifeContainer(eventChance: 1);
    final LifeController controller = await _open(container, _lifeWithAna());
    GameEvent bringing(String type, EventTriggerPhase phase) => buildEvent(
      id: type,
      conditions: EventTriggerConditions(triggerPhase: phase),
      cast: {
        'x': EventCastSlot(relationshipTypeIds: [type], createIfMissing: true),
      },
    );
    controller.eventEngine.loadEvents([
      bringing('cousin', EventTriggerPhase.afterAction),
      bringing('acquaintance', EventTriggerPhase.yearEnd),
    ]);
    final LifeEngine engine = controller.lifeEngine;
    final GameAction action = controller.getNpcActions(_ana).first;
    final Life start = container.read(lifeControllerProvider).currentLife!;
    final int nextYearDays = engine
        .progressYear(start)
        .state
        .timeRemaining;
    final int cost = controller.timeEngine.calculateAdjustedTimeCost(
      start.state,
      action,
    );
    for (int seed = 0; seed < 300; seed++) {
      final Life acted = engine.performAction(
        start.copyWith(
          seed: seed,
          state: start.state.copyWith(timeRemaining: nextYearDays + cost),
        ),
        action,
      );
      expect(acted.state.timeRemaining, nextYearDays);
      final Life turned = engine.progressYear(engine.resolveEvent(acted, 0).$1);
      final List<String> ids = [
        for (final Relationship r in turned.state.knownRelationships)
          if (r.npc.id != _ana) r.npc.id,
      ];
      expect(ids.length, greaterThanOrEqualTo(2));
      expect(ids.toSet(), hasLength(ids.length), reason: 'seed $seed');
    }
  });

  test('a program that takes more days than are left is refused', () async {
    final FakeLifeRepository repository = FakeLifeRepository();
    final ProviderContainer container = buildLifeContainer(lives: repository);
    final LifeController controller = await _open(container, _lifeWithAna());
    Future<bool> enrollWith(int days) async {
      final Life life = container.read(lifeControllerProvider).currentLife!;
      await controller.debugReplaceLife(
        life.copyWith(state: life.state.copyWith(timeRemaining: days)),
      );
      return controller.enrollInProgram(kProgram);
    }

    expect(await enrollWith(getEducationCommitmentDays() - 1), isFalse);
    expect(controller.currentEnrollment, isNull);
    expect(await enrollWith(getEducationCommitmentDays()), isTrue);
    expect(controller.currentEnrollment, isNotNull);
  });
}
