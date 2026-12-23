import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/event_caster.dart';
import 'package:alma/core/engine/event_eligibility.dart';
import 'package:alma/core/engine/event_people.dart';
import 'package:alma/core/evaluation/soul_evaluator.dart';
import 'package:alma/core/models/enums/moral_impact_source.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/rules/evaluation_rules.dart';
import 'package:alma/core/rules/subject_definitions.dart';

import 'event_answers.dart';
import 'life_record.dart';
import 'life_simulator.dart';
import 'play_style.dart';

/// What docs/features/events/life-events.md calls the pacing targets, measured
/// over simulated lives. The pacing test asserts on these numbers and
/// `tool/life_report.dart` prints them.

const int _decades = kMaxAge ~/ 10;

/// How long an unlocked follow-up has to happen, from the first moment when all
/// it says is true (its years of waiting are over, its people still fit).
const int kFollowUpYears = 10;

double average(Iterable<num> values) =>
    values.isEmpty ? 0 : values.fold<num>(0, (a, b) => a + b) / values.length;

/// The share of [items] that pass [test]; 0 without items.
double share<T>(Iterable<T> items, bool Function(T item) test) =>
    average(items.map((T item) => test(item) ? 1 : 0));

bool isFollowUp(GameEvent event) =>
    event.triggerConditions.requiredUnlockEventId != null;

/// The next scene of one story: its key is its own id. The other follow-ups are
/// scenes of a state, like being married.
bool isStoryFollowUp(GameEvent event) =>
    event.triggerConditions.requiredUnlockEventId == event.id;

/// Events in each decade of life, on average, counting only the lives that
/// lived through it. Null when none did.
List<double?> eventsPerDecade(List<LifeRecord> lives) => [
  for (int decade = 0; decade < _decades; decade++)
    () {
      final Iterable<LifeRecord> through = lives.where(
        (LifeRecord l) => l.livedTo((decade + 1) * 10),
      );
      if (through.isEmpty) return null;
      return average(
        through.map(
          (LifeRecord l) =>
              l.events.where((LivedEvent e) => e.age ~/ 10 == decade).length,
        ),
      );
    }(),
];

/// How much of the shorter life's events the other life also had, on average.
double sharedEvents(List<LifeRecord> lives) {
  final List<Set<String>> ids = [
    for (final LifeRecord life in lives)
      life.events.map((LivedEvent e) => e.event.id).toSet(),
  ]..removeWhere((Set<String> events) => events.isEmpty);
  return average([
    for (int i = 0; i < ids.length; i++)
      for (int j = i + 1; j < ids.length; j++)
        ids[i].intersection(ids[j]).length /
            (ids[i].length < ids[j].length ? ids[i] : ids[j]).length,
  ]);
}

/// Every event that happened in [lives] between two ages, both included.
Iterable<GameEvent> eventsBetween(
  List<LifeRecord> lives, [
  int from = 0,
  int to = kMaxAge,
]) => lives
    .expand((LifeRecord l) => l.events)
    .where((LivedEvent e) => e.age >= from && e.age <= to)
    .map((LivedEvent e) => e.event);

/// In how many lives each event happened, the most common first.
List<MapEntry<String, int>> livesPerEvent(List<LifeRecord> lives) {
  final Map<String, int> count = {};
  for (final GameEvent event in eventsBetween(lives)) {
    count[event.id] = (count[event.id] ?? 0) + 1;
  }
  return count.entries.toList()..sort((a, b) {
    final int byCount = b.value.compareTo(a.value);
    return byCount != 0 ? byCount : a.key.compareTo(b.key);
  });
}

/// What became of a story follow-up in the lives that unlocked it.
class FollowUpResult {
  /// Lives where an outcome unlocked it.
  int unlocked = 0;

  /// Of those, the lives where it was never true: the person no longer fits,
  /// the player is too old or died before, they have no job.
  int neverFitted = 0;

  /// The lives that ended before it had [kFollowUpYears] to happen. The numbers
  /// below leave them out.
  int cutShort = 0;

  /// The lives where it could happen, and the ones where it came in time.
  int fitted = 0;
  int happened = 0;

  void add(FollowUpResult other) {
    unlocked += other.unlocked;
    cutShort += other.cutShort;
    neverFitted += other.neverFitted;
    fitted += other.fitted;
    happened += other.happened;
  }
}

/// Watches one life as it is played, for what its record can't tell: when it
/// had someone of each relationship type, and when its follow-ups could happen.
class LifeWitness {
  LifeWitness(LifeSimulator game)
    : _eligibility = EventEligibility(
        caster: EventCaster(people: EventPeople(socialEngine: game.social)),
      ),
      _followUps = {
        for (final GameEvent e in game.events.getAllEvents())
          if (isStoryFollowUp(e)) e.id: e,
      };

  final EventEligibility _eligibility;
  final Map<String, GameEvent> _followUps;

  /// The player's age when they first had someone of the type.
  final Map<String, int> firstAgeOfType = {};

  /// The player's age when the key was first unlocked.
  final Map<String, int> unlockedAt = {};

  /// The player's age when the follow-up could happen for the first time.
  final Map<String, int> _fittedAt = {};

  void see(LifeState state) {
    for (final r in state.knownRelationships) {
      if (!r.isCurrent) continue;
      firstAgeOfType.putIfAbsent(r.displayTypeId, () => state.age);
    }
    for (final String key in state.unlockedEventIds) {
      unlockedAt.putIfAbsent(key, () => state.age);
      final GameEvent? followUp = _followUps[key];
      if (followUp == null || _fittedAt.containsKey(key) || state.isDead) {
        continue;
      }
      if (_eligibility.isEligible(followUp, state)) _fittedAt[key] = state.age;
    }
  }

  int? firstAgeOfAny(List<String> typeIds) {
    final List<int> ages = [for (final id in typeIds) ?firstAgeOfType[id]];
    return ages.isEmpty ? null : ages.reduce((a, b) => a < b ? a : b);
  }

  Map<String, FollowUpResult> followUpsOf(LifeRecord life) => {
    for (final String key in _followUps.keys)
      if (unlockedAt.containsKey(key)) key: _resultOf(key, life),
  };

  FollowUpResult _resultOf(String key, LifeRecord life) {
    final FollowUpResult result = FollowUpResult()..unlocked = 1;
    final int? fittedAt = _fittedAt[key];
    if (fittedAt == null) return result..neverFitted = 1;
    final int until = fittedAt + kFollowUpYears;
    if (!life.livedTo(until)) return result..cutShort = 1;
    final bool happened = life.events.any(
      (LivedEvent e) => e.event.id == key && e.age <= until,
    );
    return result
      ..fitted = 1
      ..happened = happened ? 1 : 0;
  }
}

typedef WatchedLife = ({LifeRecord life, LifeWitness witness});

/// The first [count] seeded lives.
List<WatchedLife> watchLives(
  LifeSimulator game,
  int count, {
  PlayStyle? style,
  EventAnswers answers = answerAtRandom,
}) => [
  for (int seed = 1; seed <= count; seed++)
    () {
      final LifeWitness witness = LifeWitness(game);
      final LifeRecord life = game.play(
        seed,
        style: style,
        answers: answers,
        onMoment: witness.see,
      );
      return (life: life, witness: witness);
    }(),
];

/// Every story follow-up that some life unlocked.
Map<String, FollowUpResult> followUpResults(List<WatchedLife> lives) {
  final Map<String, FollowUpResult> all = {};
  for (final WatchedLife w in lives) {
    w.witness.followUpsOf(w.life).forEach((String key, FollowUpResult r) {
      all.putIfAbsent(key, FollowUpResult.new).add(r);
    });
  }
  return all;
}

/// How the lives of one way of playing did with the soul's subjects.
class SubjectResults {
  SubjectResults(List<LifeRecord> lives)
    : averageAge = average(lives.map((LifeRecord l) => l.end.age)) {
    final SoulEvaluator evaluator = SoulEvaluator(
      evaluationRules: EvaluationRules(),
    );
    final Map<SoulSubjectType, List<double>> actions = {},
        events = {},
        at80 = {};
    for (final LifeRecord life in lives) {
      final LifeSummary summary = evaluator.generateLifeSummary(life.end);
      int passedInLife = 0;
      for (final SoulSubjectDefinition d in SubjectDefinitions.all) {
        double totalFrom(MoralImpactSource source) => life.end.moralImpacts
            .where((MoralImpact i) => i.axis == d.type && i.source == source)
            .fold(0, (double sum, MoralImpact i) => sum + i.effectiveImpact);
        final double ofEvents = totalFrom(MoralImpactSource.event);
        actions
            .putIfAbsent(d.type, () => [])
            .add(totalFrom(MoralImpactSource.action));
        events.putIfAbsent(d.type, () => []).add(ofEvents);
        if (life.livedTo(80)) at80.putIfAbsent(d.type, () => []).add(ofEvents);
        if (!d.evaluationRule.matches(summary)) continue;
        passes[d.type] = passes[d.type]! + 1;
        passedInLife++;
      }
      if (passedInLife == SoulSubjectType.values.length) passedAll++;
    }
    for (final SoulSubjectType type in SoulSubjectType.values) {
      fromActions[type] = average(actions[type] ?? const []);
      fromEvents[type] = average(events[type] ?? const []);
      fromEventsAt80[type] = average(at80[type] ?? const []);
    }
  }

  final double averageAge;

  /// Lives that passed the subject, and lives that passed all of them.
  final Map<SoulSubjectType, int> passes = {
    for (final SoulSubjectType type in SoulSubjectType.values) type: 0,
  };
  int passedAll = 0;

  /// All the passes of all the lives.
  int get subjectsPassed => passes.values.fold(0, (int a, int b) => a + b);

  /// The average total a life gets, by where it comes from.
  final Map<SoulSubjectType, double> fromActions = {};
  final Map<SoulSubjectType, double> fromEvents = {};

  /// [fromEvents], only in the lives that reach 80.
  final Map<SoulSubjectType, double> fromEventsAt80 = {};
}

/// The average of each skill at [age], in the lives that reach it.
Map<SkillType, double> skillsAt(int age, List<LifeRecord> lives) => {
  for (final SkillType skill in SkillType.values)
    skill: average([
      for (final LifeRecord life in lives)
        if (life.years.length > age) life.years[age].skills.getValue(skill),
    ]),
};
