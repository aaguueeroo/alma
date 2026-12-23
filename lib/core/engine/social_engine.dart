import 'package:alma/core/models/education/enrollment.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/work/employment.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/relationship_effects.dart';
import 'package:alma/core/models/social/relationship_state.dart';
import 'package:alma/core/models/social/relationship_type.dart';
import 'package:alma/core/models/social/social_action_result.dart';
import 'package:alma/core/models/social/social_state.dart';
import 'package:alma/core/models/social/social_country_config.dart';
import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/access_condition.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/engine/game_logger.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/app/constants/log_narratives.dart';

/// The category of [RelationshipCategory] whose people are always family.
const String kFamilyCategory = 'family';

/// The category of the people the player shares a job or a school with.
const String kPeerCategory = 'colleague';

const String kClassmateTypeId = 'classmate';
const String kAcquaintanceTypeId = 'acquaintance';

class SocialEngine {
  SocialCountryConfig? _countryConfig;
  List<RelationshipCategory> _relationshipTypes = [];
  List<GameAction> _socialActions = [];
  Map<String, GameAction> _socialActionsById = {};
  NpcFactory? _npcFactory;

  static const int _actionsPerYear = kSocialActionsPerYear;

  void loadData({
    required SocialCountryConfig countryConfig,
    required List<RelationshipCategory> relationshipTypes,
    required List<GameAction> socialActions,
    required NpcFactory npcFactory,
  }) {
    _countryConfig = countryConfig;
    _relationshipTypes = relationshipTypes;
    _socialActions = socialActions;
    _socialActionsById = {
      for (final GameAction action in socialActions) action.id: action,
    };
    _npcFactory = npcFactory;
  }

  bool get isLoaded => _countryConfig != null;

  SocialState initializeSocial(List<Relationship> existingRelationships) {
    final List<Relationship> migrated = existingRelationships.map((
      Relationship rel,
    ) {
      final String typeId = rel.displayTypeId;
      return rel.copyWith(
        relationshipTypeId: typeId,
        metrics: _defaultMetricsForType(typeId, rel.value),
      );
    }).toList();
    return SocialState(relationships: _normalizeFamilyAttraction(migrated));
  }

  /// Returns the 4 action IDs chosen for this relationship this year (used at year start or when meeting).
  List<String> pickYearlyActionIdsForNpc(
    Relationship relationship,
    LifeState state,
    SeededRandom rng,
  ) {
    if (!relationship.isCurrent) return [];
    final String typeId = relationship.displayTypeId;
    final List<GameAction> eligible = _socialActions.where((GameAction action) {
      if (action.relationshipTypeIds.isEmpty) return false;
      if (!action.relationshipTypeIds.contains(typeId)) return false;
      if (!_meetsAgeCondition(action, state)) return false;
      if (!_meetsConditions(action, state)) return false;
      if (!_isActionAllowedForRelationshipType(action, typeId)) return false;
      return true;
    }).toList();
    final List<GameAction> picked = rng
        .shuffled(eligible)
        .take(_actionsPerYear)
        .toList();
    return picked.map((GameAction a) => a.id).toList();
  }

  /// Returns the per-NPC actions available this year (max 4). Performed ones are excluded; no new action takes their place until next year.
  List<GameAction> pickYearlyActionsForNpc(
    Relationship relationship,
    LifeState state,
    SeededRandom rng,
  ) {
    if (!relationship.isCurrent) return [];
    final List<String> idsForYear = relationship.actionIdsThisYear.isNotEmpty
        ? relationship.actionIdsThisYear
        : pickYearlyActionIdsForNpc(relationship, state, rng);
    final Set<String> usedIds = {...relationship.usedActionIdsThisYear};
    return idsForYear
        .where((String id) => !usedIds.contains(id))
        .map((String id) => _socialActionsById[id])
        .whereType<GameAction>()
        .toList();
  }

  /// The year's actions of someone who has just become a [typeId]: the ones
  /// already used, and new ones up to the year's limit. Group actions are the
  /// player's, so they take no place among them.
  List<String> pickActionIdsForNewType(
    Relationship relationship,
    String typeId,
    LifeState state,
    SeededRandom rng,
  ) {
    final List<String> used = relationship.usedActionIdsThisYear
        .where(relationship.actionIdsThisYear.contains)
        .toList();
    final Iterable<String> unused = pickYearlyActionIdsForNpc(
      relationship.changedToType(typeId),
      state,
      rng,
    ).where((String id) => !used.contains(id));
    return [...used, ...unused].take(_actionsPerYear).toList();
  }

  /// Returns the 4 generic action IDs chosen for this year (used at year start or life creation).
  List<String> pickYearlyGenericActionIds(LifeState state, SeededRandom rng) {
    final List<GameAction> eligible = _socialActions.where((GameAction action) {
      if (action.relationshipTypeIds.isNotEmpty) return false;
      if (!_meetsAgeCondition(action, state)) return false;
      if (!_meetsConditions(action, state)) return false;
      return true;
    }).toList();
    final List<GameAction> picked = rng
        .shuffled(eligible)
        .take(_actionsPerYear)
        .toList();
    return picked.map((GameAction a) => a.id).toList();
  }

  /// Returns the generic actions available this year (max 4). Performed ones are excluded; no new action takes their place until next year.
  List<GameAction> pickYearlyGenericActions(LifeState state, SeededRandom rng) {
    final SocialState socialState = state.socialState ?? const SocialState();
    final List<String> idsForYear = socialState.genericActionIdsThisYear;
    final Set<String> performedIds = {
      ...socialState.performedGenericActionIdsThisYear,
    };
    if (idsForYear.isNotEmpty) {
      return idsForYear
          .where((String id) => !performedIds.contains(id))
          .map((String id) => _socialActionsById[id])
          .whereType<GameAction>()
          .toList();
    }
    final List<GameAction> eligible = _socialActions.where((GameAction action) {
      if (performedIds.contains(action.id)) return false;
      if (action.relationshipTypeIds.isNotEmpty) return false;
      if (!_meetsAgeCondition(action, state)) return false;
      if (!_meetsConditions(action, state)) return false;
      return true;
    }).toList();
    return rng.shuffled(eligible).take(_actionsPerYear).toList();
  }

  /// How many times the player did something with people this year. A generic
  /// action, done with several people at once, counts once; any other is done
  /// with one person at a time and counts for each.
  int countActionsThisYear(LifeState state) {
    int withOnePerson = 0;
    for (final Relationship person in state.knownRelationships) {
      for (final String id in person.usedActionIdsThisYear) {
        final GameAction? action = _socialActionsById[id];
        // Already in the list of the generic ones below.
        if (action != null && action.relationshipTypeIds.isEmpty) continue;
        withOnePerson++;
      }
    }
    final int generic =
        state.socialState?.performedGenericActionIdsThisYear.length ?? 0;
    return withOnePerson + generic;
  }

  /// Returns [LifeState] and optionally [SocialActionResult] when [targetNpcIds] is non-empty.
  /// [seed] is the life seed for deterministic NPC disposition.
  (LifeState, SocialActionResult?) performSocialAction(
    LifeState state,
    GameAction action,
    List<String> targetNpcIds,
    SeededRandom rng, {
    required int seed,
  }) {
    // Use legacy state.relationships when socialState is null (e.g. life created before social engine was loaded).
    SocialState socialState =
        state.socialState ?? SocialState(relationships: state.relationships);
    final bool isGeneric = action.relationshipTypeIds.isEmpty;
    if (targetNpcIds.isEmpty) {
      if (isGeneric) {
        socialState = socialState.copyWith(
          performedGenericActionIdsThisYear: [
            ...socialState.performedGenericActionIdsThisYear,
            action.id,
          ],
        );
      }
      state = state.copyWith(socialState: socialState);
      state = _applyReputationChange(
        state,
        action.relationshipEffects.reputation,
      );
      state = GameLogger.addLog(
        state,
        message: action.logMessage ?? '${action.name}.',
        category: LogCategory.social,
      );
      return (state, null);
    }

    final List<String> acceptedNpcIds = [];
    final List<String> rejectedNpcIds = [];

    for (final String npcId in targetNpcIds) {
      final int relIndex = socialState.relationships.indexWhere(
        (Relationship r) => r.npc.id == npcId,
      );
      if (relIndex < 0) continue;

      Relationship rel = socialState.relationships[relIndex];
      if (!rel.isCurrent) continue;
      final bool npcDeclined = _computeNpcDeclined(
        seed: seed,
        state: state,
        action: action,
        npcId: npcId,
        targetNpcIds: targetNpcIds,
        rel: rel,
        socialState: socialState,
        rng: rng,
      );

      if (npcDeclined) {
        rel = _applyDeclineConsequences(rel, action);
        rejectedNpcIds.add(npcId);
        state = GameLogger.addLog(
          state,
          message: '{npc:$npcId} couldn\'t make it this time.',
          category: LogCategory.social,
          tags: ['npc:$npcId'],
        );
      } else {
        rel = _applyActionMetrics(rel, action);
        acceptedNpcIds.add(npcId);
      }

      rel = rel.copyWith(
        usedActionIdsThisYear: [...rel.usedActionIdsThisYear, action.id],
        usedActionIds: [...rel.usedActionIds, action.id],
      );

      final List<Relationship> updatedRels = List<Relationship>.from(
        socialState.relationships,
      );
      updatedRels[relIndex] = rel;
      socialState = socialState.copyWith(relationships: updatedRels);
    }

    if (acceptedNpcIds.isNotEmpty) {
      final String message = targetNpcIds.length > 1
          ? _formatGroupActionMessage(action, acceptedNpcIds)
          : _singleNpcLogMessage(action, acceptedNpcIds.single);
      state = GameLogger.addLog(
        state,
        message: message,
        category: LogCategory.social,
        tags: acceptedNpcIds.map((String id) => 'npc:$id').toList(),
      );
    }

    if (isGeneric) {
      socialState = socialState.copyWith(
        performedGenericActionIdsThisYear: [
          ...socialState.performedGenericActionIdsThisYear,
          action.id,
        ],
      );
    }

    socialState = socialState.copyWith(
      relationships: _normalizeFamilyAttraction(socialState.relationships),
    );
    state = state.copyWith(socialState: socialState);
    state = _applyReputationChange(
      state,
      action.relationshipEffects.reputation,
    );

    final SocialActionResult result = SocialActionResult(
      acceptedNpcIds: acceptedNpcIds,
      rejectedNpcIds: rejectedNpcIds,
      resultDialogText: _buildResultDialogText(
        action: action,
        acceptedNpcIds: acceptedNpcIds,
        rejectedNpcIds: rejectedNpcIds,
        relationships: socialState.relationships,
      ),
      hadTargets: true,
    );
    return (state, result);
  }

  bool _computeNpcDeclined({
    required int seed,
    required LifeState state,
    required GameAction action,
    required String npcId,
    required List<String> targetNpcIds,
    required Relationship rel,
    required SocialState socialState,
    required SeededRandom rng,
  }) {
    final double baseChance = action.npcResponseChance > 0
        ? action.npcResponseChance
        : (action.isGroupAction ? 0.15 : 0.0);
    if (baseChance <= 0) return false;

    final int currentYear = state.currentYear;
    final int dispositionSeed = seed +
        npcId.hashCode +
        currentYear * 100 +
        action.id.hashCode;
    final SeededRandom dispositionRng = SeededRandom(dispositionSeed);
    final double baseDisposition = dispositionRng.nextDouble();
    final double dispositionContribution = baseDisposition * 0.25;

    double relationshipModifier = 0.0;
    final int overallValue = rel.metrics.overallValue;
    if (overallValue >= 60) {
      relationshipModifier = -0.15;
    } else if (overallValue <= 30) {
      relationshipModifier = 0.15;
    }

    double compatibilityModifier = 0.0;
    if (targetNpcIds.length > 1) {
      final List<String> others =
          targetNpcIds.where((String id) => id != npcId).toList();
      double avgCompatibility = 0.0;
      for (final String otherId in others) {
        avgCompatibility += _getNpcPairCompatibility(seed, npcId, otherId);
      }
      avgCompatibility /= others.length;
      compatibilityModifier = (1.0 - avgCompatibility) * 0.1;
    }

    final double declineChance = (baseChance +
            dispositionContribution -
            relationshipModifier +
            compatibilityModifier)
        .clamp(0.0, 1.0);
    return rng.chance(declineChance);
  }

  double _getNpcPairCompatibility(int seed, String npcId1, String npcId2) {
    final String key = npcId1.compareTo(npcId2) < 0
        ? '$npcId1-$npcId2'
        : '$npcId2-$npcId1';
    final SeededRandom rng = SeededRandom(seed + key.hashCode);
    return rng.nextDouble();
  }

  String _buildResultDialogText({
    required GameAction action,
    required List<String> acceptedNpcIds,
    required List<String> rejectedNpcIds,
    required List<Relationship> relationships,
  }) {
    final String acceptedPhrase = _formatNpcListPhrase(
      acceptedNpcIds,
      relationships,
    );
    final String rejectedPhrase = _formatNpcListPhrase(
      rejectedNpcIds,
      relationships,
    );

    final Map<String, String> templates = action.resultDialogTemplates;
    String template;
    if (acceptedNpcIds.isEmpty) {
      template = templates['allRejected'] ??
          'Plans fell through. You spent the time alone, but not without reflection.';
    } else if (rejectedNpcIds.isEmpty) {
      template = templates['allAccepted'] ??
          'You and $acceptedPhrase shared a memorable moment. Something in you shifted.';
    } else {
      template = templates['someRejected'] ??
          'You gathered with $acceptedPhrase. $rejectedPhrase couldn\'t join. The time together left its mark.';
    }
    return template
        .replaceAll('{accepted}', acceptedPhrase)
        .replaceAll('{rejected}', rejectedPhrase);
  }

  String _formatNpcListPhrase(
    List<String> npcIds,
    List<Relationship> relationships,
  ) {
    if (npcIds.isEmpty) return 'no one';
    final List<String> names = npcIds.map((String id) {
      final Relationship? rel = relationships
          .where((Relationship r) => r.npc.id == id)
          .firstOrNull;
      return rel?.npc.alias ?? rel?.npc.name ?? 'someone';
    }).toList();
    if (names.length == 1) return names.single;
    if (names.length == 2) return '${names[0]} and ${names[1]}';
    return '${names.sublist(0, names.length - 1).join(', ')}, and ${names.last}';
  }

  LifeState processYearEnd(LifeState state, SeededRandom rng) {
    if (_countryConfig == null) return state;
    SocialState socialState = state.socialState ?? const SocialState();

    List<Relationship> relationships = List<Relationship>.from(
      socialState.relationships,
    );

    relationships = _applyYearlyDecay(relationships);
    relationships = _applyAutoImprovement(relationships, state);
    relationships = _checkRelationshipTransitions(relationships);
    relationships = _resetYearlyTracking(relationships);
    relationships = _checkForgotten(relationships);
    relationships = _normalizeFamilyAttraction(relationships);
    relationships = relationships.map((Relationship rel) {
      final List<String> ids = pickYearlyActionIdsForNpc(rel, state, rng);
      return rel.copyWith(actionIdsThisYear: ids);
    }).toList();

    final List<String> nextYearGenericIds = pickYearlyGenericActionIds(
      state,
      rng,
    );
    socialState = socialState.copyWith(
      relationships: relationships,
      performedGenericActionIdsThisYear: [],
      genericActionIdsThisYear: nextYearGenericIds,
    );
    state = state.copyWith(socialState: socialState);

    state = _tryMeetNewNpc(state, rng);

    return state;
  }

  LifeState meetNewNpc(LifeState state, String environment, SeededRandom rng) {
    if (_npcFactory == null || _countryConfig == null) return state;
    return meetPerson(state, _typeIdForEnvironment(environment, rng), rng).$1;
  }

  /// Someone new of type [typeId] enters the life. Without [age], one that fits
  /// the type. The player reads that they met, except for family, who were
  /// always there, and when [announce] is false. Someone from work comes from
  /// the latest job, or from the latest one in [jobIds] if the player has any.
  (LifeState, Relationship) meetPerson(
    LifeState state,
    String typeId,
    SeededRandom rng, {
    int? age,
    bool announce = true,
    Iterable<String> jobIds = const [],
  }) {
    final String country =
        state.lifeData[kLifeDataCountry] as String? ?? 'default';
    final Npc npc = _npcFactory!.generateNpc(
      rng: rng,
      country: country,
      relationshipTypeId: typeId,
      playerAge: state.age,
      age: age,
    );
    final Relationship newRel = Relationship(
      npc: _isWorkPeer(typeId)
          ? npc.copyWith(
              jobId: _workplaceAmong(jobIds, state),
            )
          : npc,
      relationshipTypeId: typeId,
      value: kDefaultRelationshipValue,
      metrics: _defaultMetricsForType(typeId, kDefaultRelationshipValue),
      metAt: state.age,
    );

    final Relationship withActions = newRel.copyWith(
      actionIdsThisYear: pickYearlyActionIdsForNpc(newRel, state, rng),
    );
    final SocialState socialState =
        state.socialState ?? SocialState(relationships: state.relationships);
    state = state.copyWith(
      socialState: socialState.copyWith(
        relationships: [...socialState.relationships, withActions],
      ),
    );
    if (!announce || getCategoryForTypeId(typeId) == kFamilyCategory) {
      return (state, withActions);
    }
    final List<String> tags = ['npc:${npc.id}'];
    if (typeId == kClassmateTypeId) tags.add('show_in_education');
    if (_isWorkPeer(typeId)) tags.add('show_in_work');
    state = GameLogger.addLog(
      state,
      message: LogNarratives.socialMetNpc(
        '{npc:${npc.id}:name}',
        roleOf(withActions),
      ),
      category: LogCategory.social,
      tags: tags,
    );
    return (state, withActions);
  }

  /// The people of a job or a school the player has left become acquaintances.
  /// Whoever became something else in the meantime (a friend, a partner) stays
  /// that. [leftSchool]: the player has just finished or left a program, even if
  /// they are already enrolled in the next one.
  LifeState partWithFormerPeers(
    LifeState state,
    SeededRandom rng, {
    bool leftSchool = false,
  }) {
    if (!isLoaded) return state;
    LifeState newState = state;
    final Iterable<Relationship> people = state.knownRelationships.where(
      (Relationship r) => r.isCurrent,
    );
    for (final Relationship person in people) {
      final String typeId = person.displayTypeId;
      final bool isFormer =
          getCategoryForTypeId(typeId) == kPeerCategory &&
          (typeId == kClassmateTypeId
              ? leftSchool || !_mayShareProgram(person, state)
              : !_sharesWorkplace(person, state));
      if (!isFormer) continue;
      final List<String> actionIds = pickActionIdsForNewType(
        person,
        kAcquaintanceTypeId,
        state,
        rng,
      );
      newState = newState.withUpdatedRelationship(
        person.npc.id,
        (Relationship r) =>
            r.changedToType(kAcquaintanceTypeId, actionIds: actionIds),
      );
    }
    return newState;
  }

  /// What a person is to the player now, as said in a sentence.
  String roleOf(Relationship relationship) {
    final RelationshipSubtype? subtype = getSubtype(relationship.displayTypeId);
    return subtype?.roleNames?.forGender(relationship.npc.gender) ??
        _labelForTypeId(relationship.displayTypeId).toLowerCase();
  }

  RelationshipSubtype? getSubtype(String typeId) {
    for (final RelationshipCategory cat in _relationshipTypes) {
      for (final RelationshipSubtype sub in cat.subtypes) {
        if (sub.id == typeId) return sub;
      }
    }
    return null;
  }

  String getCategoryForTypeId(String typeId) {
    for (final RelationshipCategory cat in _relationshipTypes) {
      for (final RelationshipSubtype sub in cat.subtypes) {
        if (sub.id == typeId) return cat.category;
      }
    }
    return 'friend';
  }

  List<Relationship> _applyYearlyDecay(List<Relationship> relationships) {
    return relationships.map((Relationship rel) {
      if (!rel.isActive) return rel;
      final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
      final int decay = subtype?.decayRate ?? kRelationshipDecayPerYear;
      final double modifier = _countryConfig?.friendshipDecayModifier ?? 1.0;
      final int adjustedDecay = (decay * modifier).round();
      return rel.copyWith(
        value: (rel.value - adjustedDecay).clamp(
          kMinRelationshipValue,
          kMaxRelationshipValue,
        ),
        metrics: rel.metrics.withChange(
          affectionDelta: -adjustedDecay,
          trustDelta: -(adjustedDecay ~/ 2),
        ),
      );
    }).toList();
  }

  List<Relationship> _applyAutoImprovement(
    List<Relationship> relationships,
    LifeState state,
  ) {
    return relationships.map((Relationship rel) {
      if (!rel.isActive) return rel;
      final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
      if (subtype == null) return rel;

      bool shouldImprove = false;
      if (subtype.autoImproveWhenCohabiting && rel.cohabiting) {
        shouldImprove = true;
      }
      if (subtype.autoImproveWhenCoworking) {
        final bool sharesWork = _sharesWorkplace(rel, state);
        final bool sharesSchool = _sharesSchool(rel, state);
        if (sharesWork || sharesSchool) shouldImprove = true;
      }

      if (!shouldImprove) return rel;
      return rel.copyWith(
        value: (rel.value + kAutoImprovePerYear).clamp(
          kMinRelationshipValue,
          kMaxRelationshipValue,
        ),
        metrics: rel.metrics.withChange(
          affectionDelta: kAutoImprovePerYear,
          trustDelta: kAutoImprovePerYear ~/ 2,
        ),
      );
    }).toList();
  }

  List<Relationship> _checkRelationshipTransitions(
    List<Relationship> relationships,
  ) {
    return relationships.map((Relationship rel) {
      if (!rel.isActive) return rel;
      final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
      if (subtype == null) return rel;
      if (!subtype.canChangeAutomatically) return rel;
      if (subtype.transitionsTo == null) return rel;
      if (subtype.autoTransitionThreshold == null) return rel;
      if (rel.metrics.overallValue >= subtype.autoTransitionThreshold!) {
        return rel.changedToType(subtype.transitionsTo!);
      }
      return rel;
    }).toList();
  }

  List<Relationship> _resetYearlyTracking(List<Relationship> relationships) {
    return relationships.map((Relationship rel) {
      return rel.copyWith(usedActionIdsThisYear: []);
    }).toList();
  }

  List<Relationship> _checkForgotten(List<Relationship> relationships) {
    return relationships.map((Relationship rel) {
      if (!rel.isActive) return rel;
      final String category = getCategoryForTypeId(rel.displayTypeId);
      if (category == kFamilyCategory) return rel;
      if (rel.metrics.overallValue <= kForgottenThreshold) {
        return rel.ended();
      }
      return rel;
    }).toList();
  }

  /// Ensures family (and any type with attractionAllowed: false) always has metrics.attraction == -100.
  List<Relationship> _normalizeFamilyAttraction(
    List<Relationship> relationships,
  ) {
    const int kFamilyAttractionValue = -100;
    return relationships.map((Relationship rel) {
      final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
      if (subtype != null &&
          !subtype.attractionAllowed &&
          rel.metrics.attraction != kFamilyAttractionValue) {
        return rel.copyWith(
          metrics: rel.metrics.copyWith(attraction: kFamilyAttractionValue),
        );
      }
      return rel;
    }).toList();
  }

  LifeState _tryMeetNewNpc(LifeState state, SeededRandom rng) {
    if (_npcFactory == null || _countryConfig == null) return state;
    final bool isInSchool = _isEnrolled(state);
    final bool isWorking =
        (state.workState?.currentEmployments.isNotEmpty ?? false);

    double meetChance = _countryConfig!.meetChanceRandom;
    String environment = 'random';
    if (isInSchool && rng.chance(_countryConfig!.meetChanceSchool)) {
      meetChance = _countryConfig!.meetChanceSchool;
      environment = 'school';
    } else if (isWorking && rng.chance(_countryConfig!.meetChanceWork)) {
      meetChance = _countryConfig!.meetChanceWork;
      environment = 'work';
    } else if (rng.chance(_countryConfig!.meetChanceNeighborhood)) {
      meetChance = _countryConfig!.meetChanceNeighborhood;
      environment = 'neighborhood';
    }

    if (rng.chance(meetChance)) {
      return meetNewNpc(state, environment, rng);
    }
    return state;
  }

  String _typeIdForEnvironment(String environment, SeededRandom rng) {
    switch (environment) {
      case 'school':
        return kClassmateTypeId;
      case 'work':
        return rng.chance(0.8) ? 'colleague' : 'boss';
      case 'neighborhood':
        return kAcquaintanceTypeId;
      default:
        return kAcquaintanceTypeId;
    }
  }

  Relationship _applyActionMetrics(Relationship rel, GameAction action) {
    final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
    final RelationshipEffects eff = action.relationshipEffects;
    final int attractionDelta = (subtype != null && !subtype.attractionAllowed)
        ? 0
        : eff.attraction;
    final RelationshipState newMetrics = rel.metrics.withChange(
      affectionDelta: eff.affection,
      trustDelta: eff.trust,
      respectDelta: eff.respect,
      attractionDelta: attractionDelta,
      conflictDelta: eff.conflict,
    );
    final int newValue =
        (rel.value + ((eff.affection + eff.trust + eff.respect) ~/ 3)).clamp(
          kMinRelationshipValue,
          kMaxRelationshipValue,
        );
    return rel.copyWith(metrics: newMetrics, value: newValue);
  }

  Relationship _applyDeclineConsequences(Relationship rel, GameAction action) {
    final RelationshipSubtype? subtype = getSubtype(rel.displayTypeId);
    final Map<String, int> decline = action.npcDeclineConsequences;
    final int attractionDelta = (subtype != null && !subtype.attractionAllowed)
        ? 0
        : (decline['attractionEffect'] ?? 0);
    if (decline.isEmpty) {
      return rel.copyWith(
        metrics: rel.metrics.withChange(affectionDelta: -3, conflictDelta: 5),
      );
    }
    return rel.copyWith(
      metrics: rel.metrics.withChange(
        affectionDelta: decline['affectionEffect'] ?? 0,
        trustDelta: decline['trustEffect'] ?? 0,
        respectDelta: decline['respectEffect'] ?? 0,
        attractionDelta: attractionDelta,
        conflictDelta: decline['conflictEffect'] ?? 0,
      ),
    );
  }

  LifeState _applyReputationChange(LifeState state, int delta) {
    if (delta == 0) return state;
    final SocialState socialState = state.socialState ?? const SocialState();
    final int newReputation = (socialState.reputation + delta).clamp(
      kMinReputation,
      kMaxReputation,
    );
    return state.copyWith(
      socialState: socialState.copyWith(reputation: newReputation),
    );
  }

  String _formatGroupActionMessage(GameAction action, List<String> npcIds) {
    final String placeholdersPhrase = npcIds.length == 1
        ? '{npc:${npcIds.single}}'
        : npcIds.length == 2
        ? '{npc:${npcIds[0]}} and {npc:${npcIds[1]}}'
        : '${npcIds.sublist(0, npcIds.length - 1).map((String id) => '{npc:$id}').join(', ')} and {npc:${npcIds.last}}';
    final String base = action.logMessage ?? action.name;
    final String firstClause = base.split(RegExp(r'[,.]')).first.trim();
    final String shortBase = firstClause.replaceFirst(
      RegExp(r' together$'),
      '',
    );
    return '$shortBase with $placeholdersPhrase.';
  }

  String _singleNpcLogMessage(GameAction action, String npcId) {
    String raw = action.logMessage ?? '${action.name}.';
    raw = raw.replaceAll('{npc}', '{npc:$npcId}');
    raw = raw.replaceAll('{npc_subject}', '{npc:$npcId:subject}');
    raw = raw.replaceAll('{npc_possessive}', '{npc:$npcId:possessive}');
    return raw;
  }

  bool _meetsConditions(GameAction action, LifeState state) {
    for (final condition in action.conditions) {
      final bool met = switch (condition) {
        PreviousLevelCondition() => true,
        PreviousProgramCondition() => true,
        MinGradeCondition() => true,
        MinSkillCondition(:final skill, :final minValue) =>
          state.skills.getValue(skill) >= minValue,
        CustomCondition(:final key, :final operator, :final value) =>
          _evaluateCustomCondition(state, key, operator, value),
      };
      if (!met) return false;
    }
    return true;
  }

  bool _meetsAgeCondition(GameAction action, LifeState state) {
    if (action.minAge != null && state.age < action.minAge!) return false;
    if (action.maxAge != null && state.age > action.maxAge!) return false;
    return true;
  }

  bool _evaluateCustomCondition(
    LifeState state,
    String key,
    String operator,
    dynamic value,
  ) {
    final dynamic actual = key == 'age' ? state.age : state.lifeData[key];
    if (actual == null) return false;
    return switch (operator) {
      '>=' => (actual as num) >= (value as num),
      '>' => (actual as num) > (value as num),
      '<=' => (actual as num) <= (value as num),
      '<' => (actual as num) < (value as num),
      '==' => actual == value,
      '!=' => actual != value,
      _ => false,
    };
  }

  bool _isWorkPeer(String typeId) =>
      typeId != kClassmateTypeId &&
      getCategoryForTypeId(typeId) == kPeerCategory;

  /// Whether they work in one of the player's current jobs. Lives saved before
  /// people had a [Npc.jobId] only say when they met: someone met before the
  /// player started every current job is from an earlier one.
  bool _sharesWorkplace(Relationship rel, LifeState state) {
    if (!_isWorkPeer(rel.displayTypeId)) return false;
    final String? jobId = rel.npc.jobId;
    return (state.workState?.currentEmployments ?? const []).any(
      (Employment e) => jobId == null
          ? (rel.metAt ?? e.startAge) >= e.startAge
          : e.jobId == jobId,
    );
  }

  String? _workplaceAmong(Iterable<String> jobIds, LifeState state) {
    final Iterable<String> current =
        (state.workState?.currentEmployments ?? const []).map(
          (Employment e) => e.jobId,
        );
    return current.where(jobIds.contains).lastOrNull ?? current.lastOrNull;
  }

  /// Whether they may be from the player's current program. Only the age at
  /// which they met tells: the year before the program started can be the turn
  /// of the year in which the player enrolled, so it is not taken as earlier.
  bool _mayShareProgram(Relationship rel, LifeState state) {
    final Enrollment? program = state.educationState?.currentEnrollment;
    if (program == null || !program.isActive) return false;
    final int? metAt = rel.metAt;
    return metAt == null || metAt >= program.startAgeAt(state.age) - 1;
  }

  bool _isEnrolled(LifeState state) =>
      state.educationState?.currentEnrollment?.isActive ?? false;

  bool _sharesSchool(Relationship rel, LifeState state) =>
      rel.displayTypeId == kClassmateTypeId && _isEnrolled(state);

  RelationshipState _defaultMetricsForType(String typeId, int baseValue) {
    final RelationshipSubtype? subtype = getSubtype(typeId);
    final int scaled = ((baseValue - 50) * 0.6).round();
    final int attractionForType;
    switch (typeId) {
      case 'mother':
      case 'father':
        attractionForType = 0;
        break;
      case 'sibling':
        attractionForType = 0;
        break;
      case 'spouse':
      case 'fiance':
        attractionForType = 45 + scaled;
        break;
      case 'boyfriend_girlfriend':
        attractionForType = 40 + scaled;
        break;
      case 'best_friend':
        attractionForType = 0;
        break;
      default:
        attractionForType = 0;
    }
    const int kFamilyAttractionValue = -100;
    final int attraction = (subtype != null && !subtype.attractionAllowed)
        ? kFamilyAttractionValue
        : attractionForType;
    switch (typeId) {
      case 'mother':
      case 'father':
        return RelationshipState(
          affection: 40 + scaled,
          trust: 30 + scaled,
          respect: 20 + scaled,
          attraction: attraction,
          conflict: 10,
        );
      case 'sibling':
        return RelationshipState(
          affection: 30 + scaled,
          trust: 25 + scaled,
          respect: 15 + scaled,
          attraction: attraction,
          conflict: 15,
        );
      case 'spouse':
      case 'fiance':
        return RelationshipState(
          affection: 50 + scaled,
          trust: 40 + scaled,
          respect: 35 + scaled,
          attraction: attraction,
          conflict: 5,
        );
      case 'boyfriend_girlfriend':
        return RelationshipState(
          affection: 40 + scaled,
          trust: 25 + scaled,
          respect: 20 + scaled,
          attraction: attraction,
          conflict: 10,
        );
      case 'best_friend':
        return RelationshipState(
          affection: 40 + scaled,
          trust: 35 + scaled,
          respect: 25 + scaled,
          attraction: attraction,
          conflict: 5,
        );
      default:
        return RelationshipState(
          affection: scaled,
          trust: scaled,
          respect: scaled,
          attraction: attraction,
          conflict: 10,
        );
    }
  }

  bool _isActionAllowedForRelationshipType(GameAction action, String typeId) {
    final RelationshipSubtype? subtype = getSubtype(typeId);
    if (subtype == null) return true;
    final List<String>? allowed = subtype.allowedActionTypes;
    if (allowed == null) return true;
    final String actionType = action.socialActionType ?? 'friendly';
    return allowed.contains(actionType);
  }

  String _labelForTypeId(String typeId) {
    final RelationshipSubtype? subtype = getSubtype(typeId);
    return subtype?.label ?? typeId;
  }
}
