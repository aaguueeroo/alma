import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/enums/moral_impact_source.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/simulation/moral_impact_recorder.dart';

void main() {
  const MoralImpactRecorder recorder = MoralImpactRecorder(
    impactScale: 0.1,
    maxImpactPerAxisPerYear: 0.25,
  );

  LifeState createState({int year = 10, List<MoralImpact>? impacts}) {
    return LifeState(
      currentYear: year,
      age: year,
      health: 80,
      money: 0,
      timeRemaining: 300,
      skills: const SkillSet(),
      traits: [],
      habits: [],
      relationships: [],
      sections: [],
      hiddenMetrics: const HiddenMetrics(),
      moralImpacts: impacts ?? [],
    );
  }

  double total(LifeState state, SoulSubjectType axis) => state.moralImpacts
      .where((i) => i.axis == axis)
      .fold(0.0, (sum, i) => sum + i.effectiveImpact);

  const MoralImpactTemplate kindness = MoralImpactTemplate(
    axis: SoulSubjectType.compassion,
    weight: 1.0,
  );
  const MoralImpactTemplate cruelty = MoralImpactTemplate(
    axis: SoulSubjectType.compassion,
    weight: -2.0,
  );

  group('MoralImpactRecorder', () {
    test('records nothing for an action without moral impacts', () {
      final LifeState state = createState();
      expect(recorder.recordActionImpacts(state, const []), same(state));
    });

    test('scales the weight and marks the impact as coming from an action', () {
      final LifeState result = recorder.recordActionImpacts(createState(), [
        kindness,
      ]);
      expect(result.moralImpacts, hasLength(1));
      final MoralImpact impact = result.moralImpacts.single;
      expect(impact.effectiveImpact, closeTo(0.1, 1e-9));
      expect(impact.year, 10);
      expect(impact.source, MoralImpactSource.action);
    });

    test('keeps the difficult flag', () {
      final LifeState result = recorder.recordActionImpacts(createState(), [
        const MoralImpactTemplate(
          axis: SoulSubjectType.courage,
          weight: 1.0,
          wasDifficult: true,
        ),
      ]);
      expect(result.moralImpacts.single.wasDifficult, isTrue);
    });

    test('stops counting a subject once the yearly cap is reached', () {
      LifeState state = createState();
      for (int i = 0; i < 10; i++) {
        state = recorder.recordActionImpacts(state, [kindness]);
      }
      expect(total(state, SoulSubjectType.compassion), closeTo(0.25, 1e-9));
      expect(state.moralImpacts, hasLength(3));
    });

    test('caps each subject on its own', () {
      LifeState state = createState();
      for (int i = 0; i < 10; i++) {
        state = recorder.recordActionImpacts(state, [kindness]);
      }
      state = recorder.recordActionImpacts(state, [
        const MoralImpactTemplate(axis: SoulSubjectType.fun, weight: 1.0),
      ]);
      expect(total(state, SoulSubjectType.fun), closeTo(0.1, 1e-9));
    });

    test('starts a fresh cap each year', () {
      LifeState state = createState(year: 10);
      for (int i = 0; i < 10; i++) {
        state = recorder.recordActionImpacts(state, [kindness]);
      }
      state = state.copyWith(currentYear: 11);
      state = recorder.recordActionImpacts(state, [kindness]);
      expect(total(state, SoulSubjectType.compassion), closeTo(0.35, 1e-9));
    });

    test('bad actions take away, down to the same cap', () {
      LifeState state = recorder.recordActionImpacts(createState(), [kindness]);
      state = recorder.recordActionImpacts(state, [cruelty]);
      expect(total(state, SoulSubjectType.compassion), closeTo(-0.1, 1e-9));
      state = recorder.recordActionImpacts(state, [cruelty]);
      state = recorder.recordActionImpacts(state, [cruelty]);
      expect(total(state, SoulSubjectType.compassion), closeTo(-0.25, 1e-9));
    });

    test('event impacts of the same year do not use up the cap', () {
      final LifeState state = createState(
        impacts: [
          const MoralImpact(
            axis: SoulSubjectType.compassion,
            weight: 3.0,
            year: 10,
          ),
        ],
      );
      final LifeState result = recorder.recordActionImpacts(state, [kindness]);
      expect(total(result, SoulSubjectType.compassion), closeTo(3.1, 1e-9));
    });
  });
}
