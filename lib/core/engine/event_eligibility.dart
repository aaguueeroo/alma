import 'dart:math';

import 'package:alma/core/engine/event_caster.dart';
import 'package:alma/core/models/enums/section_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/section.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/work/employment.dart';

/// Whether everything an event says is true for a life right now.
class EventEligibility {
  const EventEligibility({required this.caster});

  final EventCaster caster;

  /// [phase] null accepts the events of every phase.
  bool isEligible(
    GameEvent event,
    LifeState state, {
    String? lastActionId,
    EventTriggerPhase? phase,
  }) {
    final EventTriggerConditions conditions = event.triggerConditions;
    return !state.eventIdsTriggeredInLife.contains(event.id) &&
        !state.eventIdsTriggeredThisYear.contains(event.id) &&
        _isInPhase(conditions, phase) &&
        state.age >= conditions.minAge &&
        state.age <= conditions.maxAge &&
        conditions.requiredTraits.every(state.traits.contains) &&
        !conditions.forbiddenTraits.any(state.traits.contains) &&
        state.displayHealth >= conditions.minHealth &&
        _follows(conditions, lastActionId) &&
        _meetsWork(conditions, state) &&
        _meetsEducation(conditions, state) &&
        _meetsSection(conditions, state) &&
        !_hasForbiddenRelationship(conditions, state) &&
        _isUnlocked(conditions, state) &&
        caster.canCast(event, state);
  }

  bool _isInPhase(EventTriggerConditions conditions, EventTriggerPhase? phase) {
    return phase == null ||
        phase == (conditions.triggerPhase ?? EventTriggerPhase.afterAction);
  }

  bool _follows(EventTriggerConditions conditions, String? lastActionId) {
    final List<String> actionIds = conditions.triggerAfterActionIds ?? const [];
    return actionIds.isEmpty || actionIds.contains(lastActionId);
  }

  bool _meetsWork(EventTriggerConditions conditions, LifeState state) {
    final List<String> jobIds = conditions.requiredJobIds ?? const [];
    if (jobIds.isEmpty) {
      return !conditions.requiresEmployment || _employments(state).isNotEmpty;
    }
    // Casual work is done and paid at once: it never becomes an employment.
    return _employments(state).any((Employment e) => jobIds.contains(e.jobId)) ||
        (state.workState?.completedCasualJobIdsThisYear ?? const []).any(
          jobIds.contains,
        );
  }

  bool _meetsEducation(EventTriggerConditions conditions, LifeState state) {
    final List<String> programIds = conditions.requiredProgramIds ?? const [];
    if (!conditions.requiresEnrollment && programIds.isEmpty) return true;
    final enrollment = state.educationState?.currentEnrollment;
    return enrollment != null &&
        enrollment.isActive &&
        (programIds.isEmpty || programIds.contains(enrollment.programId));
  }

  bool _meetsSection(EventTriggerConditions conditions, LifeState state) {
    final SectionType? section = conditions.requiredSection;
    if (section == null) return true;
    final int? performance = _performanceIn(section, state);
    return performance != null &&
        performance >= (conditions.minSectionPerformance ?? 0);
  }

  /// Work performance lives in each job, so the best job counts.
  int? _performanceIn(SectionType type, LifeState state) {
    final Iterable<int> performances = type == SectionType.work
        ? _employments(state).map((Employment e) => e.performance)
        : state.sections
              .where((Section s) => s.type == type)
              .map((Section s) => s.performance);
    return performances.isEmpty ? null : performances.reduce(max);
  }

  List<Employment> _employments(LifeState state) =>
      state.workState?.currentEmployments ?? const [];

  bool _hasForbiddenRelationship(
    EventTriggerConditions conditions,
    LifeState state,
  ) {
    final List<String> typeIds = conditions.forbiddenRelationshipTypeIds;
    return typeIds.isNotEmpty &&
        state.knownRelationships.any(
          (Relationship r) => r.isCurrent && typeIds.contains(r.displayTypeId),
        );
  }

  bool _isUnlocked(EventTriggerConditions conditions, LifeState state) {
    final String? unlockId = conditions.requiredUnlockEventId;
    if (unlockId == null) return true;
    if (!state.unlockedEventIds.contains(unlockId)) return false;
    final int? unlockYear = state.eventUnlocks[unlockId]?.year;
    return unlockYear == null ||
        state.currentYear - unlockYear >= conditions.minYearsAfterUnlock;
  }
}
