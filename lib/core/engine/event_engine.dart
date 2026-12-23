import 'dart:math';

import 'package:collection/collection.dart';
import 'package:alma/core/models/health/health_log_templates.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/event_unlock.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/models/enums/trait_type.dart';
import 'package:alma/core/engine/event_caster.dart';
import 'package:alma/core/engine/event_eligibility.dart';
import 'package:alma/core/engine/event_people.dart';
import 'package:alma/core/engine/game_logger.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/probability_engine.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/simulation/moral_impact_recorder.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/constants/log_narratives.dart';

/// Keep apart the numbers that pick an event and the ones that resolve it.
const int _kSelectionSalt = 1;
const int _kResolutionSalt = 2;
const int _kYearEndSalt = 3;
const int _kMissedActionsSalt = 4;

class EventEngine {
  EventEngine({
    required this.probabilityEngine,
    required SocialEngine socialEngine,
    this.eventChance = kBaseEventChance,
    this.moralImpactRecorder = const MoralImpactRecorder(),
  }) : _people = EventPeople(socialEngine: socialEngine);

  final ProbabilityEngine probabilityEngine;

  /// Chance that the game looks for an event after an action.
  final double eventChance;
  final MoralImpactRecorder moralImpactRecorder;

  final EventPeople _people;
  late final EventCaster _caster = EventCaster(people: _people);
  late final EventEligibility _eligibility = EventEligibility(caster: _caster);
  List<GameEvent> _events = [];
  Set<String> _healthEventIds = const {};
  HealthLogTemplates? _logTemplates;

  void loadEvents(List<GameEvent> events) {
    _events = events;
  }

  void loadHealthEventIds(Set<String> ids) {
    _healthEventIds = ids;
  }

  void loadLogTemplates(HealthLogTemplates templates) {
    _logTemplates = templates;
  }

  List<GameEvent> getAllEvents() => List.unmodifiable(_events);

  bool isHealthEvent(String eventId) => _healthEventIds.contains(eventId);

  /// Looks for an event in this moment of the life. When there is one, it waits
  /// in the returned life as its pending event. [rng] is the life's random for
  /// the current year.
  LifeState checkTriggers(
    LifeState state,
    SeededRandom rng, {
    String? lastActionId,
    EventTriggerPhase? triggerPhaseFilter,
  }) {
    if (!_hasRoom(state)) return state;
    final bool isYearEnd = triggerPhaseFilter == EventTriggerPhase.yearEnd;
    final SeededRandom momentRng = _momentRng(
      state,
      rng,
      isYearEnd ? _kYearEndSalt : _kSelectionSalt,
    );
    if (triggerPhaseFilter == EventTriggerPhase.afterAction &&
        !momentRng.chance(eventChance)) {
      return state;
    }
    return _pickEvent(
      state,
      momentRng,
      lastActionId: lastActionId,
      phase: triggerPhaseFilter,
    );
  }

  /// Makes up, in a year that has just started, for the actions the player
  /// didn't do in the one that ended: one look for an event, with their chances
  /// added up. So a life gets a similar number of events however much the player
  /// does. The events are the ones that follow an action, except those that
  /// follow one in particular.
  LifeState checkMissedActions(
    LifeState state,
    SeededRandom rng, {
    required int actionsDone,
  }) {
    if (!_hasRoom(state)) return state;
    final int missed = max(0, kReferenceActionsPerYear - actionsDone);
    final SeededRandom momentRng = _momentRng(state, rng, _kMissedActionsSalt);
    if (!momentRng.chance(eventChance * missed)) return state;
    return _pickEvent(state, momentRng, phase: EventTriggerPhase.afterAction);
  }

  bool _hasRoom(LifeState state) =>
      !state.isDead &&
      state.pendingEvent == null &&
      state.eventsTriggeredThisYear < kMaxEventsPerYear;

  /// The life with the first event that succeeds waiting in it, if any does.
  LifeState _pickEvent(
    LifeState state,
    SeededRandom momentRng, {
    String? lastActionId,
    EventTriggerPhase? phase,
  }) {
    final bool isYearEnd = phase == EventTriggerPhase.yearEnd;
    final List<GameEvent> eligible = _events
        .where(
          (GameEvent event) => _eligibility.isEligible(
            event,
            state,
            lastActionId: lastActionId,
            phase: phase,
          ),
        )
        .toList();
    // Health leads at the year end, so the stories don't lower its chances.
    bool isUrgent(GameEvent event) => isYearEnd && isHealthEvent(event.id);
    bool isFollowUp(GameEvent event) =>
        event.triggerConditions.requiredUnlockEventId != null;
    final List<GameEvent> others = eligible.whereNot(isUrgent).toList();
    final List<GameEvent> inOrder = [
      ...momentRng.shuffled(eligible.where(isUrgent).toList()),
      ...momentRng.shuffled(others.where(isFollowUp).toList()),
      ...momentRng.shuffled(others.whereNot(isFollowUp).toList()),
    ];
    for (final GameEvent event in inOrder) {
      if (probabilityEngine.rollEvent(event, state, momentRng)) {
        return _caster.cast(event, state, momentRng) ?? state;
      }
    }
    return state;
  }

  /// Makes [event] happen now, whatever its conditions. Null when there is
  /// nobody for one of its slots, or the life has ended.
  LifeState? forceEvent(LifeState state, GameEvent event, SeededRandom rng) {
    if (state.isDead) return null;
    return _caster.cast(event, state, _momentRng(state, rng, _kSelectionSalt));
  }

  /// Applies one of the choice's outcomes and says which one it was, with the
  /// names of the people it brought.
  (LifeState, EventOutcome) resolveEvent(
    LifeState state,
    GameEvent event,
    int choiceIndex,
    SeededRandom rng,
  ) {
    final SeededRandom momentRng = _momentRng(state, rng, _kResolutionSalt);
    final EventOption choice = event.choices[choiceIndex];
    final EventOutcome rolled = _rollOutcome(choice, momentRng);
    final EventConsequences consequences = rolled.consequences;
    LifeState newState = state;
    final Map<String, Relationship> newPeople = {};
    for (final MapEntry(key: slot, value: person)
        in consequences.newPeople.entries) {
      final Relationship relationship;
      (newState, relationship) = _people.bringForOutcome(
        person,
        newState,
        momentRng,
        jobIds: event.triggerConditions.requiredJobIds ?? const [],
      );
      newPeople[slot] = relationship;
    }
    final EventOutcome outcome = _caster.nameIn(rolled, newPeople);
    // From here on, the people it brought are part of the event's cast.
    event = event.copyWith(
      castNpcIds: {
        ...event.castNpcIds,
        for (final MapEntry(key: slot, value: person) in newPeople.entries)
          slot: person.npc.id,
      },
    );
    newState = newState.copyWith(
      pendingEvent: null,
      eventsTriggeredThisYear: state.eventsTriggeredThisYear + 1,
      eventIdsTriggeredThisYear: [...state.eventIdsTriggeredThisYear, event.id],
      eventIdsTriggeredInLife: [...state.eventIdsTriggeredInLife, event.id],
    );
    newState = _applySkillChanges(newState, consequences);
    newState = _applyHiddenMetricChanges(newState, consequences);
    newState = _applyHealthChange(newState, consequences);
    newState = _applyMoneyChange(newState, consequences);
    newState = _applyTraitChanges(newState, consequences, momentRng);
    newState = _applyRelationshipChanges(
      newState,
      event,
      consequences,
      momentRng,
    );
    newState = moralImpactRecorder.recordEventImpacts(
      newState,
      consequences.moralImpactTemplates,
    );
    newState = _logOutcome(newState, event, choice, outcome);
    newState = _applyCastDeaths(newState, event, consequences);
    newState = _applyUnlock(newState, event, consequences);
    newState = _applyPlayerDeath(newState, event, consequences);
    return (newState, outcome);
  }

  /// Actions of the same year share the life's seed for that year, so each
  /// moment gets its own numbers from the age, the time left and the events so
  /// far. The turn of the year still has the seed of the year that ends.
  SeededRandom _momentRng(LifeState state, SeededRandom rng, int salt) {
    return rng.derive([
      salt,
      state.age,
      state.timeRemaining,
      state.eventsTriggeredThisYear,
    ]);
  }

  EventOutcome _rollOutcome(EventOption choice, SeededRandom rng) {
    final int index = rng.pickWeighted({
      for (final (int i, EventOutcome o) in choice.outcomes.indexed)
        i: o.weight,
    });
    return choice.outcomes[index];
  }

  LifeState _applySkillChanges(
    LifeState state,
    EventConsequences consequences,
  ) {
    var skills = state.skills;
    for (final entry in consequences.skillChanges.entries) {
      skills = skills.withChange(entry.key, entry.value);
    }
    return state.copyWith(skills: skills);
  }

  LifeState _applyHiddenMetricChanges(
    LifeState state,
    EventConsequences consequences,
  ) {
    var metrics = state.hiddenMetrics;
    for (final entry in consequences.hiddenMetricChanges.entries) {
      metrics = metrics.withChange(entry.key, entry.value);
    }
    return state.copyWith(hiddenMetrics: metrics);
  }

  /// Moves the health the player sees by the event's number, up to its limits.
  LifeState _applyHealthChange(
    LifeState state,
    EventConsequences consequences,
  ) {
    final int change = consequences.healthChange;
    if (change == 0) return state;
    final HealthState? healthState = state.healthState;
    if (healthState == null) {
      return state.copyWith(
        health: (state.health + change).clamp(kMinHealthValue, kMaxHealthValue),
      );
    }
    final double min = kMinHealthValue.toDouble();
    final double max = kMaxHealthValue.toDouble();
    // What one can't take because it is at its limit, the other takes.
    final double total =
        (healthState.physicalHealth + healthState.mentalHealth + 2 * change)
            .clamp(2 * min, 2 * max);
    final double mental =
        (total - (healthState.physicalHealth + change).clamp(min, max)).clamp(
          min,
          max,
        );
    return state.copyWith(
      healthState: healthState.copyWith(
        physicalHealth: total - mental,
        mentalHealth: mental,
      ),
    );
  }

  LifeState _applyMoneyChange(LifeState state, EventConsequences consequences) {
    if (consequences.moneyChange == 0) return state;
    return state.copyWith(money: state.money + consequences.moneyChange);
  }

  LifeState _applyTraitChanges(
    LifeState state,
    EventConsequences consequences,
    SeededRandom rng,
  ) {
    final List<TraitType> traits = List<TraitType>.from(state.traits);
    for (final entry in consequences.traitChance.entries) {
      if (rng.chance(entry.value) && !traits.contains(entry.key)) {
        traits.add(entry.key);
      }
    }
    return state.copyWith(traits: traits);
  }

  LifeState _applyRelationshipChanges(
    LifeState state,
    GameEvent event,
    EventConsequences consequences,
    SeededRandom rng,
  ) {
    LifeState newState = state;
    void update(String? npcId, Relationship Function(Relationship) change) {
      if (npcId == null) return;
      newState = newState.withUpdatedRelationship(npcId, change);
    }

    update(
      consequences.relationshipTargetId,
      (Relationship r) => _changeValue(r, consequences.relationshipChange),
    );
    consequences.relationshipChanges.forEach((String slot, int change) {
      update(
        event.castNpcIds[slot],
        (Relationship r) => _changeValue(r, change),
      );
    });
    consequences.relationshipTypeChanges.forEach((String slot, String typeId) {
      final Relationship? person = newState.knownRelationships
          .where((Relationship r) => r.npc.id == event.castNpcIds[slot])
          .firstOrNull;
      if (person == null) return;
      final List<String> actionIds = _people.socialEngine
          .pickActionIdsForNewType(person, typeId, newState, rng);
      update(
        person.npc.id,
        (Relationship r) => r.changedToType(typeId, actionIds: actionIds),
      );
    });
    for (final String slot in consequences.relationshipEnds) {
      update(event.castNpcIds[slot], (Relationship r) => r.ended());
    }
    consequences.cohabitingChanges.forEach((String slot, bool cohabiting) {
      update(
        event.castNpcIds[slot],
        (Relationship r) => r.copyWith(cohabiting: cohabiting),
      );
    });
    return newState;
  }

  /// Trust moves half as much as affection, as in the yearly changes.
  Relationship _changeValue(Relationship relationship, int change) {
    return relationship.copyWith(
      value: (relationship.value + change).clamp(
        kMinRelationshipValue,
        kMaxRelationshipValue,
      ),
      metrics: relationship.metrics.withChange(
        affectionDelta: change,
        trustDelta: change ~/ 2,
      ),
    );
  }

  /// The dead stay among the people of the life, but no longer as someone the
  /// player can meet, talk to or lose touch with.
  LifeState _applyCastDeaths(
    LifeState state,
    GameEvent event,
    EventConsequences consequences,
  ) {
    LifeState newState = state;
    for (final String slot in consequences.castDeaths) {
      final Relationship? person = newState.knownRelationships
          .where((Relationship r) => r.npc.id == event.castNpcIds[slot])
          .firstOrNull;
      if (person == null) continue;
      newState = newState.withUpdatedRelationship(
        person.npc.id,
        (Relationship r) =>
            r.ended().copyWith(npc: r.npc.copyWith(isAlive: false)),
      );
      newState = GameLogger.addLog(
        newState,
        message: LogNarratives.socialPersonDied(
          _people.socialEngine.roleOf(person),
          person.npc.firstName,
        ),
        category: LogCategory.social,
        tags: [_npcTag(person.npc.id)],
      );
    }
    return newState;
  }

  /// Unlocking a key again starts it again, with the people of now. Someone who
  /// has just died or left is not remembered.
  LifeState _applyUnlock(
    LifeState state,
    GameEvent event,
    EventConsequences consequences,
  ) {
    final String? unlockId = consequences.unlockEventId;
    if (unlockId == null) return state;
    final Set<String> currentIds = {
      for (final Relationship r in state.knownRelationships)
        if (r.isCurrent) r.npc.id,
    };
    return state.copyWith(
      unlockedEventIds: [
        ...state.unlockedEventIds.where((String id) => id != unlockId),
        unlockId,
      ],
      eventUnlocks: {
        ...state.eventUnlocks,
        unlockId: EventUnlock(
          year: state.currentYear,
          castNpcIds: {
            for (final MapEntry(key: slot, value: npcId)
                in event.castNpcIds.entries)
              if (currentIds.contains(npcId)) slot: npcId,
          },
        ),
      },
    );
  }

  LifeState _logOutcome(
    LifeState state,
    GameEvent event,
    EventOption choice,
    EventOutcome outcome,
  ) {
    final String? targetId = outcome.consequences.relationshipTargetId;
    return GameLogger.addLog(
      state,
      message: outcome.logMessage ?? '${event.title}: ${choice.description}',
      category: isHealthEvent(event.id)
          ? LogCategory.health
          : LogCategory.event,
      tags: [
        'event:${event.id}',
        ...event.castNpcIds.values.map(_npcTag),
        if (targetId != null) _npcTag(targetId),
      ],
    );
  }

  String _npcTag(String npcId) => 'npc:$npcId';

  LifeState _applyPlayerDeath(
    LifeState state,
    GameEvent event,
    EventConsequences consequences,
  ) {
    final String message;
    final String cause;
    if (consequences.causesDeath) {
      message =
          _logTemplates?.resolveEvent('lifeEndedDuringEvent', {
            'eventTitle': event.title,
          }) ??
          LogNarratives.lifeDiedEvent(event.title);
      cause = 'Event: ${event.title}';
    } else if (consequences.healthChange < 0 && state.displayHealth <= 0) {
      message = LogNarratives.lifeDiedHealth;
      cause = 'Health reached zero';
    } else {
      return state;
    }
    return GameLogger.addLog(
      state,
      message: message,
      category: LogCategory.life,
    ).copyWith(isDead: true, causeOfDeath: cause);
  }
}
