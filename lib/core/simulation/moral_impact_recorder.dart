import 'package:alma/core/models/enums/moral_impact_source.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/rules/moral_impact_tuning.dart';

/// Records on the life the moral impacts of a player's action, scaled and capped
/// per subject and year, and those of an event, only scaled, as set in
/// [MoralImpactTuning].
class MoralImpactRecorder {
  const MoralImpactRecorder({
    this.impactScale = MoralImpactTuning.actionImpactScale,
    this.maxImpactPerAxisPerYear =
        MoralImpactTuning.maxActionImpactPerAxisPerYear,
    this.eventImpactScale = MoralImpactTuning.eventImpactScale,
  });

  final double impactScale;
  final double maxImpactPerAxisPerYear;
  final double eventImpactScale;

  static const double _epsilon = 1e-9;

  LifeState recordActionImpacts(
    LifeState state,
    List<MoralImpactTemplate> templates,
  ) {
    if (templates.isEmpty) return state;
    final int year = state.currentYear;
    final Map<SoulSubjectType, double> yearTotals = _actionTotalsForYear(
      state.moralImpacts,
      year,
    );
    final List<MoralImpact> newImpacts = <MoralImpact>[];
    for (final MoralImpactTemplate template in templates) {
      if (template.weight == 0) continue;
      final double current = yearTotals[template.axis] ?? 0.0;
      final double wanted =
          template.weight * template.contextMultiplier * impactScale;
      final double allowed =
          (current + wanted).clamp(
            -maxImpactPerAxisPerYear,
            maxImpactPerAxisPerYear,
          ) -
          current;
      if (allowed.abs() < _epsilon) continue;
      yearTotals[template.axis] = current + allowed;
      newImpacts.add(
        MoralImpact(
          axis: template.axis,
          weight: template.weight,
          contextMultiplier: allowed / template.weight,
          year: year,
          wasDifficult: template.wasDifficult,
          source: MoralImpactSource.action,
        ),
      );
    }
    if (newImpacts.isEmpty) return state;
    return state.copyWith(moralImpacts: [...state.moralImpacts, ...newImpacts]);
  }

  LifeState recordEventImpacts(
    LifeState state,
    List<MoralImpactTemplate> templates,
  ) {
    if (templates.isEmpty) return state;
    return state.copyWith(
      moralImpacts: [
        ...state.moralImpacts,
        for (final MoralImpactTemplate template in templates)
          MoralImpact(
            axis: template.axis,
            weight: template.weight,
            contextMultiplier: template.contextMultiplier * eventImpactScale,
            year: state.currentYear,
            wasDifficult: template.wasDifficult,
            source: MoralImpactSource.event,
          ),
      ],
    );
  }

  /// Impacts are appended in time order, so this year's are at the end.
  Map<SoulSubjectType, double> _actionTotalsForYear(
    List<MoralImpact> impacts,
    int year,
  ) {
    final Map<SoulSubjectType, double> totals = <SoulSubjectType, double>{};
    for (int i = impacts.length - 1; i >= 0; i--) {
      final MoralImpact impact = impacts[i];
      if (impact.year != year) break;
      if (impact.source != MoralImpactSource.action) continue;
      totals[impact.axis] =
          (totals[impact.axis] ?? 0.0) + impact.effectiveImpact;
    }
    return totals;
  }
}
