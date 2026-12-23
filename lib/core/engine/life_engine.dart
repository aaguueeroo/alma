import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/engine/health_engine.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/game_log.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/education/education_state.dart';
import 'package:alma/core/models/work/work_state.dart';
import 'package:alma/core/models/social/social_state.dart';
import 'package:alma/app/constants/log_narratives.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/simulation/action_processor.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/engine/education_engine.dart';
import 'package:alma/core/engine/work_engine.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/starting_age_assigner.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/constants/time_constants.dart';
import 'package:uuid/uuid.dart';

const int _kSocialGenericActionRngOffset = 600;

class LifeEngine {
  LifeEngine({
    required this.actionProcessor,
    required this.healthEngine,
    required this.eventEngine,
    required this.educationEngine,
    required this.workEngine,
    required this.socialEngine,
  });

  final ActionProcessor actionProcessor;
  final HealthEngine healthEngine;
  final EventEngine eventEngine;
  final EducationEngine educationEngine;
  final WorkEngine workEngine;
  final SocialEngine socialEngine;
  static const Uuid _uuid = Uuid();

  Life createLife({
    required String soulId,
    required LifeTemplate template,
    required int seed,
    int? initialTimeRemaining,
    String? name,
  }) {
    final int timeRemaining = initialTimeRemaining ?? kDaysPerYear;
    final List<Relationship> startingRelationships = template.startingNpcs
        .map(
          (npc) => Relationship(
            npc: npc,
            relationshipTypeId: npc.relationshipTypeId,
          ),
        )
        .toList();
    SocialState? socialState = socialEngine.isLoaded
        ? socialEngine.initializeSocial(startingRelationships)
        : null;
    HealthState? healthState;
    if (healthEngine.isLoaded) {
      final SeededRandom rng = SeededRandom(seed);
      healthState = healthEngine.initializeHealth(rng, template.startingHealth);
    }
    final Map<String, dynamic> lifeData = <String, dynamic>{
      kLifeDataCountry: template.country,
      'name': ?name,
    };
    LifeState initialState = LifeState(
      currentYear: 1,
      age: kStartingAge,
      health: template.startingHealth,
      money: template.startingMoney,
      healthState: healthState,
      timeRemaining: timeRemaining,
      skills: template.startingSkills,
      traits: template.startingTraits,
      habits: [],
      relationships: startingRelationships,
      sections: template.startingSections,
      hiddenMetrics: const HiddenMetrics(),
      educationState: const EducationState(),
      workState: const WorkState(),
      socialState: socialState,
      lifeData: lifeData,
      logs: [
        GameLog(
          age: kStartingAge,
          message: LogNarratives.lifeBorn,
          category: LogCategory.life,
        ),
      ],
    );
    initialState = StartingAgeAssigner.assign(initialState, seed);
    socialState = initialState.socialState;
    if (socialState != null && socialEngine.isLoaded) {
      final SeededRandom rng = SeededRandom(
        seed + 1 * _kSocialGenericActionRngOffset + kStartingAge,
      );
      final List<String> genericIds = socialEngine.pickYearlyGenericActionIds(
        initialState,
        rng,
      );
      socialState = socialState.copyWith(genericActionIdsThisYear: genericIds);
      final List<Relationship> rels = socialState.relationships;
      final List<Relationship> relsWithActions = rels.map((Relationship rel) {
        final List<String> actionIds = socialEngine.pickYearlyActionIdsForNpc(
          rel,
          initialState,
          rng,
        );
        return rel.copyWith(actionIdsThisYear: actionIds);
      }).toList();
      socialState = socialState.copyWith(relationships: relsWithActions);
      initialState = initialState.copyWith(socialState: socialState);
    }
    return Life(
      id: _uuid.v4(),
      soulId: soulId,
      seed: seed,
      templateId: template.id,
      state: initialState,
    );
  }

  Life performAction(Life life, GameAction action, {String? workJobContext}) {
    final SeededRandom rng = _createRng(life);
    final LifeState newState = actionProcessor.performAction(
      life.state,
      action,
      rng,
      workJobContext: workJobContext,
    );
    return life.copyWith(state: newState);
  }

  /// The life after the choice, and the outcome the choice had. The outcome is
  /// null when there was no event to resolve.
  (Life, EventOutcome?) resolveEvent(Life life, int choiceIndex) {
    final GameEvent? event = life.state.pendingEvent;
    if (event == null) return (life, null);
    final (LifeState newState, EventOutcome outcome) = eventEngine.resolveEvent(
      life.state,
      event,
      choiceIndex,
      _createRng(life),
    );
    return (life.copyWith(state: newState), outcome);
  }

  /// Makes [event] happen now, whatever its conditions (for debug use). Null
  /// when nobody in the life can fill its cast, or the life has ended.
  Life? triggerEvent(Life life, GameEvent event) {
    final LifeState? newState = eventEngine.forceEvent(
      life.state,
      event,
      _createRng(life),
    );
    return newState == null ? null : life.copyWith(state: newState);
  }

  /// Gives an age to the people of lives saved before everyone had one.
  Life withPeopleAges(Life life) =>
      life.copyWith(state: StartingAgeAssigner.assign(life.state, life.seed));

  Life quitJob(Life life, String jobId) =>
      withCurrentPeers(life.copyWith(state: workEngine.quitJob(life.state, jobId)));

  Life dropOut(Life life) =>
      withCurrentPeers(life.copyWith(state: educationEngine.dropOut(life.state)));

  /// The life where only the people of the current jobs and school are still
  /// colleagues, bosses and classmates.
  Life withCurrentPeers(Life life) => life.copyWith(
    state: socialEngine.partWithFormerPeers(life.state, _createRng(life)),
  );

  Life progressYear(Life life) {
    final SeededRandom rng = _createRng(life);
    final LifeState newState = actionProcessor.processNextYear(life.state, rng);
    return life.copyWith(state: newState);
  }

  bool isLifeOver(Life life) {
    return life.state.isDead;
  }

  SeededRandom _createRng(Life life) {
    return SeededRandom(
      life.seed + life.state.currentYear * 1000 + life.state.age,
    );
  }
}
