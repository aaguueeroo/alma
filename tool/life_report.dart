import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';

import '../test/helpers/asset_files.dart';
import '../test/helpers/event_answers.dart';
import '../test/helpers/life_record.dart';
import '../test/helpers/life_simulator.dart';
import '../test/helpers/life_statistics.dart';
import '../test/helpers/play_style.dart';
import 'command_options.dart';

/// Plays many lives and prints how the events are spread over them, next to the
/// pacing targets of docs/features/events/life-events.md.
///
///     dart run tool/life_report.dart [--lives 200] [--content assets/data]
///         [--compare <other content>] [--event-chance 0.03]
void main(List<String> arguments) {
  final CommandOptions options = CommandOptions(arguments, {
    'lives',
    'content',
    'compare',
    'event-chance',
  });
  final int count = int.parse(options['lives'] ?? '200');
  final double chance = double.parse(
    options['event-chance'] ?? '$kBaseEventChance',
  );
  final String? compared = options['compare'];
  final LifeSimulator game = LifeSimulator(
    eventChance: chance,
    events: readEventContent(options['content'] ?? kGameContent),
  );
  final List<WatchedLife> watched = watchLives(game, count);
  final List<LifeRecord> lives = [for (final w in watched) w.life];

  print(
    '$count lives, ordinary player, events answered at random, '
    'event chance $chance',
  );
  _printPacing(lives);
  _printStoryline(watched);
  _printEvents(lives, game.events.getAllEvents());
  _printFollowUps(watched);
  _printSubjects(count, game, LifeSimulator(events: kNoEvents));
  _printSkills('this content', lives);
  if (compared != null) {
    final LifeSimulator other = LifeSimulator(
      eventChance: chance,
      events: readEventContent(compared),
    );
    _printSkills('compared content', [
      for (int seed = 1; seed <= count; seed++) other.play(seed),
    ]);
  }
}

String _n(double? value) => value?.toStringAsFixed(1) ?? '-';
String _percent(double value) => '${(value * 100).round()}%';

void _title(String text) => print('\n== $text');

void _printPacing(List<LifeRecord> lives) {
  _title('Pacing');
  final List<LifeRecord> old = [
    for (final LifeRecord l in lives)
      if (l.livedTo(80)) l,
  ];
  final List<int> counts = [for (final l in old) l.events.length]..sort();
  print(
    'Age at death ${_n(average(lives.map((l) => l.end.age)))}, '
    'actions a year '
    '${_n(average(lives.map((l) => l.actionCount / l.years.length)))}',
  );
  print('Events per life: ${_n(average(lives.map((l) => l.events.length)))}');
  if (counts.isNotEmpty) {
    print(
      'Events in the ${old.length} lives that reach 80: '
      '${_n(average(counts))} on average, ${counts.first} to '
      '${counts.last}; ${_percent(share(counts, (n) => n >= 30 && n <= 55))} '
      'have 30 to 55',
    );
  }
  print(
    'Per decade, in the lives that lived through it: '
    '${eventsPerDecade(lives).map(_n).join(' ')}',
  );
  print('Shared by two lives: ${_percent(sharedEvents(lives))}');
  print(
    'Follow-ups: ${_percent(share(eventsBetween(lives), isFollowUp))} of '
    'the events (${_percent(share(eventsBetween(lives), isStoryFollowUp))} '
    'next scenes of a story, the rest scenes of a state)',
  );
  print(
    'Not follow-ups between 30 and 55: '
    '${_percent(1 - share(eventsBetween(lives, 30, 55), isFollowUp))}',
  );
}

void _printStoryline(List<WatchedLife> watched) {
  _title('Love and family');
  const Map<String, List<String>> milestones = {
    'someone casual': ['situationship'],
    'a partner': ['boyfriend_girlfriend', 'fiance', 'spouse'],
    'a wedding': ['spouse'],
    'a child': ['child'],
    'a grandchild': ['grandchild'],
  };
  milestones.forEach((String name, List<String> types) {
    String shareAt(int age) {
      final reached = watched.where((w) => w.life.livedTo(age));
      return '${_percent(share(reached, (w) {
        final int? first = w.witness.firstAgeOfAny(types);
        return first != null && first <= age;
      }))} of the ${reached.length} lives that reach $age by then';
    }

    final Iterable<int> ages = watched
        .map((w) => w.witness.firstAgeOfAny(types))
        .nonNulls;
    print(
      '$name: ${shareAt(60)}, ${shareAt(75)}; '
      'the first at ${_n(average(ages))} on average',
    );
  });
}

void _printEvents(List<LifeRecord> lives, List<GameEvent> all) {
  _title('Events');
  final List<MapEntry<String, int>> count = livesPerEvent(lives);
  print(
    'In the most lives: '
    '${count.take(10).map((e) => '${e.key} ${e.value}').join(', ')}',
  );
  final Set<String> happened = {for (final e in count) e.key};
  final List<String> never = [
    for (final GameEvent e in all)
      if (!happened.contains(e.id)) e.id,
  ];
  print('Never (${never.length} of ${all.length}): ${never.join(', ')}');
}

void _printFollowUps(List<WatchedLife> watched) {
  _title('Story follow-ups, within $kFollowUpYears years of being possible');
  final Map<String, FollowUpResult> results = followUpResults(watched);
  final FollowUpResult total = FollowUpResult();
  results.values.forEach(total.add);
  String line(String name, FollowUpResult r) =>
      '${name.padRight(40)} ${[r.unlocked, r.neverFitted, r.cutShort, r.fitted, r.happened].map((n) => '$n'.padLeft(9)).join()}'
      '${(r.fitted == 0 ? '-' : _percent(r.happened / r.fitted)).padLeft(9)}';
  print(
    '${''.padRight(40)}   unlocked never fit cut short   fitted happened    share',
  );
  print(line('ALL', total));
  for (final key in results.keys.toList()..sort()) {
    print(line(key, results[key]!));
  }
  _title('States: lives that entered them');
  final Map<String, int> states = {};
  for (final WatchedLife w in watched) {
    for (final String key in w.witness.unlockedAt.keys) {
      if (!results.containsKey(key)) states[key] = (states[key] ?? 0) + 1;
    }
  }
  print(states.entries.map((e) => '${e.key} ${e.value}').join(', '));
}

void _printSubjects(
  int count,
  LifeSimulator game,
  LifeSimulator withoutEvents,
) {
  _title(
    'Subjects: lives that pass (average total from actions + from events; '
    'from events in the lives that reach 80)',
  );
  print(
    'Thresholds: ${[for (final s in SoulSubjectType.values) '${s.name} ${subjectThreshold(s).round()}'].join(', ')}',
  );
  void row(String name, LifeSimulator game, PlayStyle style, EventAnswers a) {
    final SubjectResults r = SubjectResults([
      for (int seed = 1; seed <= count; seed++)
        game.play(seed, style: style, answers: a),
    ]);
    print(
      '${name.padRight(22)} ${[for (final s in SoulSubjectType.values) '${s.name} ${r.passes[s]} (${_n(r.fromActions[s])} + '
            '${_n(r.fromEvents[s])}; ${_n(r.fromEventsAt80[s])})'].join(' | ')} | ALL SIX ${r.passedAll}',
    );
  }

  for (final String style in ['ordinary', 'virtuous']) {
    final PlayStyle play = kPlayStyles[style]!;
    row('$style, no events', withoutEvents, play, answerAtRandom);
    kEventAnswers.forEach((String name, EventAnswers answers) {
      row('$style, $name', game, play, answers);
    });
  }
}

void _printSkills(String name, List<LifeRecord> lives) {
  _title('Skills with $name');
  for (final int age in [30, 50]) {
    final Map<SkillType, double> skills = skillsAt(age, lives);
    print(
      'at $age: ${skills.entries.map((e) => '${e.key.name} ${_n(e.value)}').join(', ')}',
    );
  }
}
