import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/education_engine.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/health_engine.dart';
import 'package:alma/core/engine/life_engine.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/engine/time_engine.dart';
import 'package:alma/core/engine/work_engine.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/education/education_program.dart';
import 'package:alma/core/models/education/education_prompt.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/health/condition_definition.dart';
import 'package:alma/core/models/health/health_action.dart';
import 'package:alma/core/models/health/health_log_templates.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/health/symptom.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/life_maintenance_item.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/social_state.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job.dart';
import 'package:alma/core/rules/education_country_config.dart';
import 'package:alma/core/rules/habit_rules.dart';
import 'package:alma/core/rules/trait_rules.dart';
import 'package:alma/core/rules/work_country_config.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/simulation/habit_processor.dart';
import 'package:alma/core/simulation/moral_impact_recorder.dart';
import 'package:alma/core/simulation/relationship_processor.dart';

import 'asset_files.dart';
import 'event_answers.dart';
import 'life_record.dart';
import 'play_style.dart';
import 'social_engine_fixture.dart';

/// Plays whole lives without the UI, with the real engines and the real content
/// files, the way the life screen does: each year it takes the actions the game
/// offers, performs the ones its [PlayStyle] wants while there is time, answers
/// the events as its [EventAnswers] say, and moves to the next year.
///
/// The balance test, the pacing test and the commands in `tool/` all play with
/// it, so their numbers can be compared.
class LifeSimulator {
  /// [events] null plays with the events of the game; an empty content, with
  /// none.
  LifeSimulator({this.eventChance = kBaseEventChance, EventContent? events}) {
    const String data = 'assets/data';
    T first<T>(String path, T Function(Map<String, dynamic>) fromJson) =>
        readModels(path, fromJson).first;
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
        readJsonMap('$data/health/health_log_templates.json'),
      ),
    );
    _time.loadLifeMaintenance(
      readModels('$data/life_maintenance.json', LifeMaintenanceItem.fromJson),
    );
    final EventContent content = events ?? readEventContent();
    _events
      ..loadEvents([...content.life, ...content.health])
      ..loadHealthEventIds(content.health.map((GameEvent e) => e.id).toSet());
  }

  final double eventChance;

  final List<LifeTemplate> templates = readModels(
    'assets/data/life_templates.json',
    LifeTemplate.fromJson,
  );

  EventEngine get events => _events;
  SocialEngine get social => _social;

  final HealthEngine _health = HealthEngine();
  final SocialEngine _social = buildSocialEngine();
  late final EventEngine _events = EventEngine(
    probabilityEngine: ProbabilityEngine(),
    socialEngine: _social,
    eventChance: eventChance,
  );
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

  /// Plays one life from birth to death, or until [untilAge]. [template] null
  /// takes one by the seed. [onMoment] sees the life after everything that
  /// happens in it.
  LifeRecord play(
    int seed, {
    PlayStyle? style,
    EventAnswers answers = answerAtRandom,
    LifeTemplate? template,
    int untilAge = kMaxAge + 1,
    void Function(LifeState state)? onMoment,
  }) => _Playthrough(
    this,
    style: style ?? kOrdinaryStyle,
    answers: answers,
    template: template ?? templates[seed % templates.length],
    seed: seed,
    onMoment: onMoment,
  ).play(untilAge);
}

/// One life while it is being played.
class _Playthrough {
  _Playthrough(
    this.game, {
    required this.style,
    required this.answers,
    required this.template,
    required int seed,
    this.onMoment,
  }) : _rng = SeededRandom(seed * 7919 + 13),
       _life = game._engine.createLife(
         soulId: 'simulated-soul',
         template: template,
         seed: seed,
         initialTimeRemaining: game._time.getInitialTimeRemainingForNewLife(),
       );

  static const MoralImpactRecorder _recorder = MoralImpactRecorder();

  final LifeSimulator game;
  final PlayStyle style;
  final EventAnswers answers;
  final LifeTemplate template;
  final void Function(LifeState state)? onMoment;

  /// The player's own luck, apart from the life's.
  final SeededRandom _rng;
  final List<LifeState> _years = [];
  final List<LivedEvent> _lived = [];
  Life _life;
  int _actionCount = 0;

  LifeState get _state => _life.state;

  LifeRecord play(int untilAge) {
    while (!_state.isDead && _state.age < untilAge) {
      _years.add(_state);
      _settlePrompts();
      _findWork();
      _study();
      _work();
      _meetPeople();
      _careForHealth();
      _settlePrompts();
      if (_state.isDead) break;
      _become(game._engine.progressYear(_life).state);
    }
    return LifeRecord(
      seed: _life.seed,
      country: template.country,
      years: _years,
      events: _lived,
      actionCount: _actionCount,
      end: _state,
    );
  }

  void _become(LifeState state) {
    _life = _life.copyWith(state: state);
    onMoment?.call(state);
  }

  /// A generator of the year, apart for each [salt], as the screens use.
  SeededRandom _yearRng(int salt) =>
      SeededRandom(_life.seed + _state.currentYear * salt + _state.age);

  void _answerEvents() {
    while (_state.pendingEvent != null) {
      final GameEvent event = _state.pendingEvent!;
      final int age = _state.age;
      final int choice = answers(event, _state, _rng);
      final (Life next, EventOutcome? outcome) = game._engine.resolveEvent(
        _life,
        choice,
      );
      _lived.add((
        age: age,
        event: event,
        choiceIndex: choice,
        outcome: outcome!,
      ));
      _become(next.state);
    }
  }

  void _settlePrompts() {
    _answerEvents();
    final EducationPrompt? prompt = _state.educationState?.pendingPrompt;
    if (prompt != null) {
      final LifeState next = prompt.availablePrograms.isEmpty
          ? game._education.declineEnrollment(_state)
          : game._education.enrollInProgram(
              _state,
              _rng.derive([_state.age]).pickRandom(prompt.availablePrograms),
              initialPerformance: prompt.carryOverPerformance,
            );
      _become(
        next.educationState?.pendingPrompt != null
            ? game._education.declineEnrollment(next)
            : next,
      );
    }
    if (_state.workState?.pendingPrompt != null) {
      _become(game._work.dismissPrompt(_state));
    }
    final SocialState? social = _state.socialState;
    if (social?.pendingPrompt != null) {
      _become(
        _state.copyWith(socialState: social!.copyWith(pendingPrompt: null)),
      );
    }
  }

  void _findWork() {
    final bool isBusy =
        (_state.workState?.currentEmployments.isNotEmpty ?? false) ||
        _state.educationState?.currentEnrollment != null;
    if (isBusy || _state.age < kMinWorkingAge) return;
    final List<Job> jobs = game._work.getAvailableJobs(_state, _yearRng(200));
    if (jobs.isEmpty) return;
    _become(game._work.applyToJob(_state, _rng.derive([_state.age]).pickRandom(jobs), _yearRng(300)));
    _settlePrompts();
  }

  void _study() {
    final Enrollment? enrollment = _state.educationState?.currentEnrollment;
    if (enrollment == null) return;
    game._education
        .pickYearlyActions(enrollment, _yearRng(100))
        .forEach(_perform);
  }

  void _work() {
    final List<Employment> employments =
        _state.workState?.currentEmployments ?? const [];
    if (employments.isEmpty) return;
    game._work.pickYearlyActions(employments, _yearRng(500)).forEach((
      String jobId,
      List<GameAction> offered,
    ) {
      for (final GameAction action in offered) {
        _perform(action, jobId: jobId);
      }
    });
  }

  void _meetPeople() {
    final List<Relationship> people = _state.knownRelationships
        .where((Relationship r) => r.isCurrent)
        .toList();
    for (final GameAction action in game._social.pickYearlyGenericActions(
      _state,
      _yearRng(600),
    )) {
      _perform(
        action,
        npcIds: [
          if (action.isGroupAction)
            for (final Relationship r in people.take(2)) r.npc.id,
        ],
      );
    }
    for (final Relationship person in people) {
      final List<GameAction> offered = game._social.pickYearlyActionsForNpc(
        person,
        _state,
        SeededRandom(
          _life.seed +
              _state.currentYear * 700 +
              _state.age +
              person.npc.id.hashCode,
        ),
      );
      for (final GameAction action in offered) {
        _perform(action, npcIds: [person.npc.id]);
      }
    }
  }

  void _careForHealth() {
    final HealthState? health = _state.healthState;
    if (health == null) return;
    for (final HealthAction action in game._health.getHealthActionsByIds(
      health.generalActionIdsThisYear,
    )) {
      if (_state.isDead) return;
      if (!style(action.moralImpactTemplates, _rng)) continue;
      final HealthState after = game._health.performGeneralAction(
        _state.healthState!,
        action,
        _yearRng(1000),
      );
      _become(
        _recorder.recordActionImpacts(
          _state.copyWith(healthState: after),
          action.moralImpactTemplates,
        ),
      );
    }
  }

  void _perform(GameAction action, {String? jobId, List<String>? npcIds}) {
    if (_state.isDead) return;
    if (!style(action.moralImpactTemplates, _rng)) return;
    final int cost = game._time.calculateAdjustedTimeCost(_state, action);
    if (_state.timeRemaining < cost) return;
    _actionCount++;
    LifeState ready = _state;
    if (npcIds != null) {
      ready = game._social
          .performSocialAction(
            _state,
            action,
            npcIds,
            _yearRng(800),
            seed: _life.seed,
          )
          .$1;
    }
    _become(
      game._engine
          .performAction(
            _life.copyWith(state: ready),
            action,
            workJobContext: jobId,
          )
          .state,
    );
    _settlePrompts();
  }
}
