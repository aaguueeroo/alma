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
import 'package:alma/core/models/education/education_prompt.dart';
import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/health/health_action.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/social_state.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/work/job.dart';
import 'package:alma/core/rules/habit_rules.dart';
import 'package:alma/core/rules/trait_rules.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/simulation/habit_processor.dart';
import 'package:alma/core/simulation/moral_impact_recorder.dart';
import 'package:alma/core/simulation/relationship_processor.dart';
import 'package:alma/data/seed/seed_loader.dart';

/// Decides whether a simulated player performs an offered action, given the
/// moral impacts written on it in the JSON data.
typedef PlayStyle =
    bool Function(List<MoralImpactTemplate> impacts, SeededRandom rng);

/// Plays whole lives without the UI, with the real engines and the real JSON
/// data, the way the life screen does: each year it takes the actions the game
/// offers, performs the ones its [PlayStyle] wants, and moves to the next year.
/// Used by the balance tests to check that subjects can be passed.
class LifeSimulator {
  LifeSimulator._({
    required this.lifeEngine,
    required this.healthEngine,
    required this.educationEngine,
    required this.workEngine,
    required this.socialEngine,
    required this.timeEngine,
    required this.templates,
  });

  final LifeEngine lifeEngine;
  final HealthEngine healthEngine;
  final EducationEngine educationEngine;
  final WorkEngine workEngine;
  final SocialEngine socialEngine;
  final TimeEngine timeEngine;
  final List<LifeTemplate> templates;

  static const MoralImpactRecorder _recorder = MoralImpactRecorder();
  static const int _maxYears = 130;

  static Future<LifeSimulator> load() async {
    final SeedLoader seedLoader = SeedLoader();
    final HealthEngine healthEngine = HealthEngine();
    final TimeEngine timeEngine = TimeEngine(healthEngine: healthEngine);
    final EducationEngine educationEngine = EducationEngine(
      healthEngine: healthEngine,
    );
    final WorkEngine workEngine = WorkEngine(healthEngine: healthEngine);
    final SocialEngine socialEngine = SocialEngine();
    final EventEngine eventEngine = EventEngine(
      probabilityEngine: ProbabilityEngine(),
      socialEngine: socialEngine,
    );
    final NpcFactory npcFactory = NpcFactory();
    const String country = 'default';

    final List<GameEvent> events = await seedLoader.loadEvents();
    final List<GameEvent> healthEvents = await seedLoader.loadHealthEvents();
    eventEngine.loadEvents([...events, ...healthEvents]);
    eventEngine.loadHealthEventIds(healthEvents.map((e) => e.id).toSet());
    educationEngine.loadData(
      countryConfig: await seedLoader.loadEducationCountryConfig(country),
      programs: await seedLoader.loadEducationPrograms(),
      educationActions: await seedLoader.loadEducationActions(),
    );
    timeEngine.loadLifeMaintenance(await seedLoader.loadLifeMaintenance());
    workEngine.loadData(
      countryConfig: await seedLoader.loadWorkCountryConfig(country),
      jobs: await seedLoader.loadJobs(),
      workActions: await seedLoader.loadWorkActions(),
    );
    npcFactory.loadNameRepository(await seedLoader.loadNameRepository(country));
    socialEngine.loadData(
      countryConfig: await seedLoader.loadSocialCountryConfig(country),
      relationshipTypes: await seedLoader.loadRelationshipTypes(),
      socialActions: await seedLoader.loadSocialActions(),
      npcFactory: npcFactory,
    );
    final logTemplates = await seedLoader.loadHealthLogTemplates();
    healthEngine.loadData(
      conditionDefinitions: await seedLoader.loadConditions(),
      symptoms: await seedLoader.loadSymptoms(),
      healthActions: await seedLoader.loadHealthActions(),
      logTemplates: logTemplates,
    );
    eventEngine.loadLogTemplates(logTemplates);

    final ActionProcessor actionProcessor = ActionProcessor(
      timeEngine: timeEngine,
      healthEngine: healthEngine,
      eventEngine: eventEngine,
      educationEngine: educationEngine,
      workEngine: workEngine,
      socialEngine: socialEngine,
      traitRules: TraitRules(),
      relationshipProcessor: RelationshipProcessor(socialEngine: socialEngine),
      habitProcessor: HabitProcessor(habitRules: HabitRules()),
    );
    return LifeSimulator._(
      lifeEngine: LifeEngine(
        actionProcessor: actionProcessor,
        healthEngine: healthEngine,
        eventEngine: eventEngine,
        educationEngine: educationEngine,
        workEngine: workEngine,
        socialEngine: socialEngine,
      ),
      healthEngine: healthEngine,
      educationEngine: educationEngine,
      workEngine: workEngine,
      socialEngine: socialEngine,
      timeEngine: timeEngine,
      templates: await seedLoader.loadLifeTemplates(),
    );
  }

  /// Plays one life from birth to death and returns its final state.
  LifeState playLife({required int seed, required PlayStyle style}) {
    final SeededRandom playerRng = SeededRandom(seed * 7919 + 13);
    Life life = lifeEngine.createLife(
      soulId: 'balance-soul',
      template: templates[seed % templates.length],
      seed: seed,
      initialTimeRemaining: timeEngine.getInitialTimeRemainingForNewLife(),
    );
    for (int i = 0; i < _maxYears && !life.state.isDead; i++) {
      life = _settlePrompts(life, playerRng);
      life = _findWork(life);
      life = _playEducation(life, style, playerRng);
      life = _playWork(life, style, playerRng);
      life = _playSocial(life, style, playerRng);
      life = _playHealth(life, style, playerRng);
      life = _settlePrompts(life, playerRng);
      if (life.state.isDead) break;
      life = lifeEngine.progressYear(life);
    }
    return life.state;
  }

  Life _settlePrompts(Life life, SeededRandom playerRng) {
    for (int i = 0; i < 20 && life.state.pendingEvent != null; i++) {
      final int choices = life.state.pendingEvent!.choices.length;
      life = lifeEngine.resolveEvent(life, playerRng.nextInt(choices)).$1;
    }
    final EducationPrompt? eduPrompt = life.state.educationState?.pendingPrompt;
    if (eduPrompt != null) {
      final LifeState next = eduPrompt.availablePrograms.isEmpty
          ? educationEngine.declineEnrollment(life.state)
          : educationEngine.enrollInProgram(
              life.state,
              eduPrompt.availablePrograms.first,
              initialPerformance: eduPrompt.carryOverPerformance,
            );
      life = life.copyWith(
        state: next.educationState?.pendingPrompt != null
            ? educationEngine.declineEnrollment(next)
            : next,
      );
    }
    if (life.state.workState?.pendingPrompt != null) {
      life = life.copyWith(state: workEngine.dismissPrompt(life.state));
    }
    final SocialState? social = life.state.socialState;
    if (social?.pendingPrompt != null) {
      life = life.copyWith(
        state: life.state.copyWith(
          socialState: social!.copyWith(pendingPrompt: null),
        ),
      );
    }
    return life;
  }

  Life _findWork(Life life) {
    final LifeState state = life.state;
    final bool employed =
        state.workState?.currentEmployments.isNotEmpty ?? false;
    final bool studying = state.educationState?.currentEnrollment != null;
    if (employed || studying || state.age < 16) return life;
    final List<Job> jobs = workEngine.getAvailableJobs(
      state,
      SeededRandom(life.seed + state.currentYear * 200 + state.age),
    );
    if (jobs.isEmpty) return life;
    final LifeState next = workEngine.applyToJob(
      state,
      jobs.first,
      SeededRandom(life.seed + state.currentYear * 300 + state.age),
    );
    return _settlePrompts(life.copyWith(state: next), SeededRandom(life.seed));
  }

  Life _playEducation(Life life, PlayStyle style, SeededRandom playerRng) {
    final Enrollment? enrollment = life.state.educationState?.currentEnrollment;
    if (enrollment == null) return life;
    final List<GameAction> offered = educationEngine.pickYearlyActions(
      enrollment,
      SeededRandom(life.seed + life.state.currentYear * 100 + life.state.age),
    );
    for (final GameAction action in offered) {
      life = _perform(life, action, style, playerRng);
    }
    return life;
  }

  Life _playWork(Life life, PlayStyle style, SeededRandom playerRng) {
    final List<Employment> employments =
        life.state.workState?.currentEmployments ?? <Employment>[];
    if (employments.isEmpty) return life;
    final Map<String, List<GameAction>> offered = workEngine.pickYearlyActions(
      employments,
      SeededRandom(life.seed + life.state.currentYear * 500 + life.state.age),
    );
    for (final MapEntry<String, List<GameAction>> entry in offered.entries) {
      for (final GameAction action in entry.value) {
        life = _perform(life, action, style, playerRng, jobId: entry.key);
      }
    }
    return life;
  }

  Life _playSocial(Life life, PlayStyle style, SeededRandom playerRng) {
    final SocialState? social = life.state.socialState;
    if (social == null) return life;
    final List<Relationship> active = social.relationships
        .where((Relationship r) => r.isActive)
        .toList();
    final List<GameAction> generic = socialEngine.pickYearlyGenericActions(
      life.state,
      SeededRandom(life.seed + life.state.currentYear * 600 + life.state.age),
    );
    for (final GameAction action in generic) {
      final List<String> targets = action.isGroupAction
          ? active.take(2).map((Relationship r) => r.npc.id).toList()
          : <String>[];
      life = _perform(life, action, style, playerRng, npcIds: targets);
    }
    for (final Relationship rel in active) {
      final List<GameAction> offered = socialEngine.pickYearlyActionsForNpc(
        rel,
        life.state,
        SeededRandom(
          life.seed +
              life.state.currentYear * 700 +
              life.state.age +
              rel.npc.id.hashCode,
        ),
      );
      for (final GameAction action in offered) {
        life = _perform(
          life,
          action,
          style,
          playerRng,
          npcIds: <String>[rel.npc.id],
        );
      }
    }
    return life;
  }

  Life _playHealth(Life life, PlayStyle style, SeededRandom playerRng) {
    final HealthState? health = life.state.healthState;
    if (health == null) return life;
    final List<HealthAction> offered = healthEngine.getHealthActionsByIds(
      health.generalActionIdsThisYear,
    );
    for (final HealthAction action in offered) {
      if (life.state.isDead || life.state.pendingEvent != null) break;
      if (!style(action.moralImpactTemplates, playerRng)) continue;
      final HealthState next = healthEngine.performGeneralAction(
        life.state.healthState!,
        action,
        SeededRandom(
          life.seed + life.state.currentYear * 1000 + life.state.age,
        ),
      );
      life = life.copyWith(
        state: _recorder.recordActionImpacts(
          life.state.copyWith(healthState: next),
          action.moralImpactTemplates,
        ),
      );
    }
    return life;
  }

  Life _perform(
    Life life,
    GameAction action,
    PlayStyle style,
    SeededRandom playerRng, {
    String? jobId,
    List<String>? npcIds,
  }) {
    if (life.state.isDead) return life;
    if (!style(action.moralImpactTemplates, playerRng)) return life;
    final int cost = timeEngine.calculateAdjustedTimeCost(life.state, action);
    if (life.state.timeRemaining < cost) return life;
    if (npcIds != null) {
      final (LifeState next, _) = socialEngine.performSocialAction(
        life.state,
        action,
        npcIds,
        SeededRandom(life.seed + life.state.currentYear * 800 + life.state.age),
        seed: life.seed,
      );
      life = life.copyWith(state: next);
    }
    life = lifeEngine.performAction(life, action, workJobContext: jobId);
    return _settlePrompts(life, playerRng);
  }
}
