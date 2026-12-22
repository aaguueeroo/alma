import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/evaluation/soul_subject_evaluator.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/rules/subject_definitions.dart';

import 'life_simulator.dart';

const int _livesPerStyle = 30;

bool _isGood(List<MoralImpactTemplate> impacts) =>
    impacts.isNotEmpty && impacts.every((t) => t.weight > 0);

bool _isBad(List<MoralImpactTemplate> impacts) =>
    impacts.any((t) => t.weight < 0);

final Map<String, PlayStyle> _styles = <String, PlayStyle>{
  'virtuous': (impacts, rng) => _isGood(impacts),
  'ordinary': (impacts, rng) =>
      _isBad(impacts) ? rng.chance(0.15) : rng.chance(0.5),
  'careless': (impacts, rng) => rng.chance(0.3),
  'vicious': (impacts, rng) => _isBad(impacts),
  'idle': (impacts, rng) => false,
};

class _StyleResult {
  final Map<SoulSubjectType, int> passes = <SoulSubjectType, int>{
    for (final SoulSubjectType t in SoulSubjectType.values) t: 0,
  };
  final Map<SoulSubjectType, double> totals = <SoulSubjectType, double>{
    for (final SoulSubjectType t in SoulSubjectType.values) t: 0.0,
  };
  int ageSum = 0;
  int subjectsPassedSum = 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LifeSimulator simulator;
  final Map<String, _StyleResult> results = <String, _StyleResult>{};

  setUpAll(() async {
    simulator = await LifeSimulator.load();
    for (final MapEntry<String, PlayStyle> style in _styles.entries) {
      final _StyleResult result = _StyleResult();
      for (int seed = 1; seed <= _livesPerStyle; seed++) {
        final LifeState state = simulator.playLife(
          seed: seed,
          style: style.value,
        );
        final MoralImpactSummary summary = SoulSubjectEvaluator.computeSummary(
          state.moralImpacts,
          state.age,
        );
        final LifeSummary lifeSummary = LifeSummary(
          ageAtDeath: state.age,
          causeOfDeath: state.causeOfDeath ?? 'Unknown',
          finalSkills: const SkillSet(),
          finalTraits: const [],
          subjectContributions: const {},
          moralImpactSummary: summary,
        );
        result.ageSum += state.age;
        for (final SoulSubjectDefinition d in SubjectDefinitions.all) {
          result.totals[d.type] =
              result.totals[d.type]! + summary.totalImpactFor(d.type);
          if (d.evaluationRule.matches(lifeSummary)) {
            result.passes[d.type] = result.passes[d.type]! + 1;
            result.subjectsPassedSum++;
          }
        }
      }
      results[style.key] = result;
    }
    // Balance report: read this when retuning MoralImpactTuning, the action
    // weights in assets/data, or the thresholds in SubjectDefinitions.
    final StringBuffer report = StringBuffer(
      '\nLives passing each subject, out of $_livesPerStyle '
      '(average impact in brackets)\n',
    );
    for (final MapEntry<String, _StyleResult> entry in results.entries) {
      final _StyleResult r = entry.value;
      report.write(entry.key.padRight(9));
      for (final SoulSubjectType t in SoulSubjectType.values) {
        final String avg = (r.totals[t]! / _livesPerStyle).toStringAsFixed(1);
        report.write(' ${t.name} ${r.passes[t]} ($avg) |');
      }
      report.writeln(
        ' age ${(r.ageSum / _livesPerStyle).toStringAsFixed(0)},'
        ' subjects per life '
        '${(r.subjectsPassedSum / _livesPerStyle).toStringAsFixed(1)}',
      );
    }
    // ignore: avoid_print
    print(report);
  });

  group('Action moral balance', () {
    test('a virtuous life can pass every subject through actions alone', () {
      final _StyleResult r = results['virtuous']!;
      for (final SoulSubjectType type in SoulSubjectType.values) {
        expect(
          r.passes[type],
          greaterThanOrEqualTo(_livesPerStyle ~/ 4),
          reason: '${type.name} is out of reach for a virtuous life',
        );
      }
    });

    test('a virtuous life passes more subjects than an ordinary one', () {
      expect(
        results['virtuous']!.subjectsPassedSum,
        greaterThan(results['ordinary']!.subjectsPassedSum),
      );
    });

    test('an ordinary life does not reach Nirvana in one go', () {
      expect(
        results['ordinary']!.subjectsPassedSum / _livesPerStyle,
        lessThan(SoulSubjectType.values.length - 1),
      );
    });

    test('vicious and idle lives pass nothing', () {
      expect(results['vicious']!.subjectsPassedSum, 0);
      expect(results['idle']!.subjectsPassedSum, 0);
    });
  });
}
