import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/evaluation/soul_subject_evaluator.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/rules/moral_impact_tuning.dart';
import 'package:alma/core/rules/subject_definitions.dart';
import 'package:alma/core/rules/subject_evaluation_rule.dart';

/// Which choice of an event a simulated player takes.
typedef EventAnswers =
    int Function(GameEvent event, LifeState state, SeededRandom rng);

/// The ways of answering events, by the name the commands take.
final Map<String, EventAnswers> kEventAnswers = <String, EventAnswers>{
  'random': answerAtRandom,
  for (final SoulSubjectType subject in SoulSubjectType.values)
    subject.name: leaningTo(subject),
  'balanced': answerForAllSubjects,
};

int answerAtRandom(GameEvent event, LifeState state, SeededRandom rng) =>
    rng.nextInt(event.choices.length);

/// Always the choice whose outcomes give [subject] the most, on average.
EventAnswers leaningTo(SoulSubjectType subject) =>
    (GameEvent event, LifeState state, SeededRandom rng) => _best(
      event,
      rng,
      (EventOption choice) => _expectedImpact(choice, subject),
    );

/// The player who wants to pass every subject in one life: the choice that
/// brings the subjects still missing closest to their thresholds.
int answerForAllSubjects(GameEvent event, LifeState state, SeededRandom rng) {
  final MoralImpactSummary soFar = SoulSubjectEvaluator.computeSummary(
    state.moralImpacts,
    state.age,
  );
  return _best(event, rng, (EventOption choice) {
    double missing = 0;
    for (final SoulSubjectType subject in SoulSubjectType.values) {
      final double threshold = subjectThreshold(subject);
      final double after =
          soFar.totalImpactFor(subject) + _expectedImpact(choice, subject);
      if (after < threshold) missing += (threshold - after) / threshold;
    }
    return -missing;
  });
}

/// The total impact that passes [subject].
double subjectThreshold(SoulSubjectType subject) =>
    (SubjectDefinitions.getByType(subject)!.evaluationRule
            as WeightedImpactRule)
        .minTotalImpact;

/// The best choice; at random among equals.
int _best(
  GameEvent event,
  SeededRandom rng,
  double Function(EventOption choice) worth,
) {
  final List<double> worths = event.choices.map(worth).toList();
  final double most = worths.reduce((a, b) => a > b ? a : b);
  return rng.pickRandom([
    for (final (int i, double w) in worths.indexed)
      if (w == most) i,
  ]);
}

double _expectedImpact(EventOption choice, SoulSubjectType subject) {
  double impact = 0;
  double weight = 0;
  for (final EventOutcome outcome in choice.outcomes) {
    weight += outcome.weight;
    for (final MoralImpactTemplate t
        in outcome.consequences.moralImpactTemplates) {
      if (t.axis == subject) {
        impact += outcome.weight * t.weight * t.contextMultiplier;
      }
    }
  }
  return weight == 0
      ? 0
      : impact / weight * MoralImpactTuning.eventImpactScale;
}
