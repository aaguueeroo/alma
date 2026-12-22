import 'dart:convert';
import 'dart:io';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/education_engine.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/health_engine.dart';
import 'package:alma/core/engine/life_engine.dart';
import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/engine/time_engine.dart';
import 'package:alma/core/engine/work_engine.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/education/education_program.dart';
import 'package:alma/core/models/enums/action_category.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/health/condition_definition.dart';
import 'package:alma/core/models/health/health_action.dart';
import 'package:alma/core/models/health/health_log_templates.dart';
import 'package:alma/core/models/health/symptom.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/life_maintenance_item.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/name_repository.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/relationship_type.dart';
import 'package:alma/core/models/social/social_country_config.dart';
import 'package:alma/core/models/work/job.dart';
import 'package:alma/core/rules/education_country_config.dart';
import 'package:alma/core/rules/habit_rules.dart';
import 'package:alma/core/rules/trait_rules.dart';
import 'package:alma/core/rules/work_country_config.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/simulation/habit_processor.dart';
import 'package:alma/core/simulation/relationship_processor.dart';

import 'asset_files.dart';

/// Plays whole lives with the real engines and the real content files, as a
/// player who takes what comes: studies, works, sees people, picks any choice.
class LifeSimulator {
  LifeSimulator({double eventChance = kBaseEventChance})
    : _events = EventEngine(
        probabilityEngine: ProbabilityEngine(),
        eventChance: eventChance,
      ) {
    const String data = 'assets/data';
    T first<T>(String path, T Function(Map<String, dynamic>) fromJson) =>
        readModels(path, fromJson).first;
    _social.loadData(
      countryConfig: first(
        '$data/social/social_country_config.json',
        SocialCountryConfig.fromJson,
      ),
      relationshipTypes: readModels(
        '$data/social/relationship_types.json',
        RelationshipCategory.fromJson,
      ),
      socialActions: _socialActions,
      npcFactory: NpcFactory()
        ..loadNameRepository(
          NameRepository.fromJson(_readMap('$data/social/names/default.json')),
        ),
    );
    _education.loadData(
      countryConfig: first(
        '$data/education/country_configs.json',
        EducationCountryConfig.fromJson,
      ),
      programs: readModels(
        '$data/education/programs.json',
        EducationProgram.fromJson,
      ),
      educationActions: readModels(
        '$data/education/education_actions.json',
        GameAction.fromJson,
      ),
    );
    _work.loadData(
      countryConfig: first(
        '$data/work/work_country_configs.json',
        WorkCountryConfig.fromJson,
      ),
      jobs: readModels('$data/work/jobs.json', Job.fromJson),
      workActions: readModels(
        '$data/work/work_actions.json',
        GameAction.fromJson,
      ),
    );
    _health.loadData(
      conditionDefinitions: readModels(
        '$data/health/conditions.json',
        ConditionDefinition.fromJson,
      ),
      symptoms: readModels('$data/health/symptoms.json', Symptom.fromJson),
      healthActions: readModels(
        '$data/health/health_actions.json',
        HealthAction.fromJson,
      ),
      logTemplates: HealthLogTemplates.fromJson(
        _readMap('$data/health/health_log_templates.json'),
      ),
    );
    _time.loadLifeMaintenance(
      readModels('$data/life_maintenance.json', LifeMaintenanceItem.fromJson),
    );
    _events.loadEvents([...readLifeEvents(), ...readHealthEvents()]);
  }

  static const int _actionsPerYear = 6;
  static const int _workingAge = 18;
  static const int _retirementAge = 67;

  final List<GameAction> _socialActions = readModels(
    'assets/data/social/social_actions.json',
    GameAction.fromJson,
  );
  final List<LifeTemplate> _templates = readModels(
    'assets/data/life_templates.json',
    LifeTemplate.fromJson,
  );

  final HealthEngine _health = HealthEngine();
  final SocialEngine _social = SocialEngine();
  final EventEngine _events;
  late final TimeEngine _time = TimeEngine(healthEngine: _health);
  late final EducationEngine _education = EducationEngine(
    healthEngine: _health,
  );
  late final WorkEngine _work = WorkEngine(healthEngine: _health);
  late final LifeEngine _engine = LifeEngine(
    actionProcessor: ActionProcessor(
      timeEngine: _time,
      healthEngine: _health,
      eventEngine: _events,
      educationEngine: _education,
      workEngine: _work,
      socialEngine: _social,
      traitRules: TraitRules(),
      relationshipProcessor: RelationshipProcessor(socialEngine: _social),
      habitProcessor: HabitProcessor(habitRules: HabitRules()),
    ),
    healthEngine: _health,
    eventEngine: _events,
    educationEngine: _education,
    workEngine: _work,
    socialEngine: _social,
  );

  /// The events of a life of [years] years, with the age at which each came.
  /// The life goes on after a death, so that every life has the same length.
  /// [onYear] sees the life at the start of each year.
  List<({int age, String eventId})> play(
    int seed, {
    required int years,
    void Function(LifeState state)? onYear,
  }) {
    final SeededRandom player = SeededRandom(seed);
    final List<({int age, String eventId})> happened = [];
    Life life = _engine.createLife(
      soulId: 'soul',
      template: _templates[seed % _templates.length],
      seed: seed * 7919,
      initialTimeRemaining: _time.getInitialTimeRemainingForNewLife(),
    );
    void resolvePendingEvent() {
      final GameEvent? event = life.state.pendingEvent;
      if (event == null) return;
      happened.add((age: life.state.age, eventId: event.id));
      life = _engine
          .resolveEvent(life, player.nextInt(event.choices.length))
          .$1;
    }

    while (life.state.age < years) {
      resolvePendingEvent();
      life = life.copyWith(state: _studyOrWork(life.state, player));
      onYear?.call(life.state);
      for (int i = 0; i < _actionsPerYear; i++) {
        life = _act(life, player);
        resolvePendingEvent();
      }
      life = _engine.progressYear(life.copyWith(state: _alive(life.state)));
    }
    return happened;
  }

  LifeState _alive(LifeState state) =>
      state.copyWith(isDead: false, causeOfDeath: null);

  LifeState _studyOrWork(LifeState state, SeededRandom player) {
    final List<EducationProgram> programs =
        state.educationState?.pendingPrompt?.availablePrograms ?? const [];
    if (programs.isNotEmpty) {
      return _education.enrollInProgram(state, player.pickRandom(programs));
    }
    final bool isBusy =
        state.educationState?.currentEnrollment != null ||
        (state.workState?.currentEmployments.isNotEmpty ?? false);
    if (isBusy || state.age < _workingAge || state.age >= _retirementAge) {
      return state;
    }
    final List<Job> jobs = _work.getAvailableJobs(state, player);
    if (jobs.isEmpty) return state;
    return _work.applyToJob(state, player.pickRandom(jobs), player);
  }

  /// One of the actions the screens offer this year, if there is time for it.
  Life _act(Life life, SeededRandom player) {
    final LifeState state = life.state;
    final enrollment = state.educationState?.currentEnrollment;
    final employments = state.workState?.currentEmployments ?? const [];
    final List<Relationship> people = state.knownRelationships
        .where((Relationship r) => r.isCurrent)
        .toList();
    final List<({GameAction action, String? npcId, String? jobId})> options = [
      if (enrollment != null)
        for (final a in _education.pickYearlyActions(enrollment, player))
          (action: a, npcId: null, jobId: null),
      for (final entry
          in _work.pickYearlyActions(employments, player).entries)
        for (final a in entry.value) (action: a, npcId: null, jobId: entry.key),
      for (final a in _social.pickYearlyGenericActions(state, player))
        (action: a, npcId: null, jobId: null),
      for (final Relationship r in people)
        for (final a in _social.pickYearlyActionsForNpc(r, state, player))
          (action: a, npcId: r.npc.id, jobId: null),
    ].where((o) {
      final int cost = _time.calculateAdjustedTimeCost(state, o.action);
      return cost <= state.timeRemaining;
    }).toList();
    if (options.isEmpty) return life;
    final option = player.pickRandom(options);
    Life ready = life;
    if (option.action.category == ActionCategory.social) {
      ready = life.copyWith(
        state: _social
            .performSocialAction(
              state,
              option.action,
              [?option.npcId],
              player,
              seed: life.seed,
            )
            .$1,
      );
    }
    return _engine.performAction(
      ready,
      option.action,
      workJobContext: option.jobId,
    );
  }

  static Map<String, dynamic> _readMap(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}
