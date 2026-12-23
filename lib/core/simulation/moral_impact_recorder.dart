import 'package:alma/core/models/enums/moral_impact_source.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/rules/moral_impact_tuning.dart';

/// Records the moral impacts of a player's action on the life, scaled and
/// capped per subject and year as set in [MoralImpactTuning].
class MoralImpactRecorder {
  const MoralImpactRecorder({
    this.impactScale = MoralImpactTuning.actionImpactScale,
    this.maxImpactPerAxisPerYear =
        MoralImpactTuning.maxActionImpactPerAxisPerYear,
  });

  final double impactScale;
  final double maxImpactPerAxisPerYear;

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
