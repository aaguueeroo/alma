import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';

import '../../helpers/asset_files.dart';
import '../../helpers/life_simulator.dart';
import '../../helpers/life_statistics.dart';
import '../../helpers/play_style.dart';

const int _livesPerStyle = 30;

Map<String, SubjectResults> _play(LifeSimulator simulator) => {
  for (final MapEntry<String, PlayStyle> style in kPlayStyles.entries)
    style.key: SubjectResults([
      for (int seed = 1; seed <= _livesPerStyle; seed++)
        LifeSubjects(simulator.play(seed, style: style.value)),
    ]),
};

/// Read it when retuning MoralImpactTuning, the action weights in assets/data,
/// or the thresholds in SubjectDefinitions.
String _report(String title, Map<String, SubjectResults> results) {
  final StringBuffer report = StringBuffer(
    '\nLives passing each subject $title, out of $_livesPerStyle '
    '(average impact in brackets)\n',
  );
  results.forEach((String style, SubjectResults r) {
    report.write(style.padRight(9));
    for (final SoulSubjectType t in SoulSubjectType.values) {
      final double total = r.fromActions[t]! + r.fromEvents[t]!;
      report.write(' ${t.name} ${r.passes[t]} (${total.toStringAsFixed(1)}) |');
    }
    report.writeln(
      ' age ${r.averageAge.toStringAsFixed(0)}, subjects per life '
      '${(r.subjectsPassed / _livesPerStyle).toStringAsFixed(1)}',
    );
  });
  return report.toString();
}

void main() {
  late final Map<String, SubjectResults> results;
  late final Map<String, SubjectResults> withoutEvents;

  setUpAll(() {
    results = _play(LifeSimulator(events: readEventContent(contentUnderTest)));
    withoutEvents = _play(LifeSimulator(events: kNoEvents));
    // ignore: avoid_print
    print(
      _report('with events', results) +
          _report('without events', withoutEvents),
    );
  });

  group('Action moral balance', () {
    test('a virtuous life can pass every subject through actions alone', () {
      final SubjectResults r = withoutEvents['virtuous']!;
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
        results['virtuous']!.subjectsPassed,
        greaterThan(results['ordinary']!.subjectsPassed),
      );
    });

    test('an ordinary life does not reach Nirvana in one go', () {
      expect(
        results['ordinary']!.subjectsPassed / _livesPerStyle,
        lessThan(SoulSubjectType.values.length - 1),
      );
    });

    test('vicious and idle lives pass nothing', () {
      expect(results['vicious']!.subjectsPassed, 0);
      expect(results['idle']!.subjectsPassed, 0);
    });
  });
}
