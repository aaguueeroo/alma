import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';

import '../test/helpers/asset_files.dart';
import '../test/helpers/event_answers.dart';
import '../test/helpers/event_targets.dart';
import '../test/helpers/life_record.dart';
import '../test/helpers/life_simulator.dart';
import '../test/helpers/life_statistics.dart';
import '../test/helpers/play_style.dart';
import 'command_options.dart';

/// Plays many lives and prints how the events are spread over them, next to the
/// pacing targets of docs/features/events/life-events.md.
///
///     dart run tool/life_report.dart [--lives 200] [--content assets/data]
///         [--compare <other content>] [--event-chance <chance>]
Future<void> main(List<String> arguments) async {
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
  final String content = options['content'] ?? kGameContent;
  final String? compared = options['compare'];
  final Map<String, WatchedStyle> players = await watchEveryPlayer(
    count,
    readEvents: () => readEventContent(content),
    eventChance: chance,
  );
  final WatchedStyle watched = players[kOrdinary]!;
  final List<LifeRecord> lives = [for (final w in watched) w.life];

  print(
    '$count lives, events answered at random, event chance $chance. Ordinary '
    'player unless it says another',
  );
  players.forEach((String style, WatchedStyle seen) {
    _printPacing(style, [for (final w in seen) w.life]);
    _printStoryline(seen);
  });
  final EventContent played = readEventContent(content);
  final List<GameEvent> events = [...played.life, ...played.health];
  _printEvents(watched, events);
  _printFollowUps(watched, events);
  final Map<String, Map<String, SubjectResults>> runs = {
    for (final String style in [kOrdinary, kModerate, 'virtuous'])
      style: await playEveryAnswer(
        count,
        style: style,
        readEvents: () => readEventContent(content),
        eventChance: chance,
      ),
  };
  _printSubjects(count, runs);
  _printSkills('this content', lives);
  _title('Targets');
  checkTargets(
    players,
    events,
    ordinary: runs[kOrdinary]!,
    moderate: runs[kModerate]!,
  ).forEach(print);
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

void _printPacing(String style, List<LifeRecord> lives) {
  _title('Pacing, $style player');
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
  for (final Milestone milestone in Milestone.values) {
    print(
      '${milestone.label}: '
      '${[
        for (final int age in [60, 75]) '${_percent(milestone.shareBy(age, watched))} by $age',
      ].join(', ')}, '
      'in the lives that reach it; the first at '
      '${_n(average(watched.map(milestone.firstAge).nonNulls))} on average',
    );
  }
}

void _printEvents(List<WatchedLife> watched, List<GameEvent> all) {
  _title(
    'Events: lives they happened in, of all, and of the ones where they were '
    'possible (! over 35% of all, or under 1% of the possible)',
  );
  final List<EventShare> shares = [
    for (final GameEvent e in all) EventShare(e, watched),
  ]..sort((a, b) => b.happened.compareTo(a.happened));
  for (final EventShare s in shares) {
    final bool isOdd =
        s.possible > 0 && (s.ofAll > 0.35 || s.ofPossible < 0.01);
    print(
      '${isOdd && !isFollowUp(s.event) ? '!' : ' '} '
      '${s.event.id.padRight(32)} ${_percent(s.ofAll).padLeft(5)} '
      '${(s.possible == 0 ? '-' : _percent(s.ofPossible)).padLeft(5)} of '
      '${s.possible}${isFollowUp(s.event) ? ' (follow-up)' : ''}',
    );
  }
  print(
    'Never (${shares.where((s) => s.happened == 0).length} of ${all.length}): '
    '${[for (final s in shares)
      if (s.happened == 0) s.event.id].join(', ')}',
  );
}

void _printFollowUps(List<WatchedLife> watched, List<GameEvent> events) {
  _title('Story follow-ups, within $kFollowUpYears years of being possible');
  final Map<String, FollowUpResult> results = followUpResults(watched, events);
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

void _printSubjects(int count, Map<String, Map<String, SubjectResults>> runs) {
  _title(
    'Subjects: lives that pass (average total from actions + from events; '
    'from events in the lives that reach 80)',
  );
  print(
    'Thresholds: ${[for (final s in SoulSubjectType.values) '${s.name} ${subjectThreshold(s).round()}'].join(', ')}',
  );
  runs.forEach((String style, Map<String, SubjectResults> byAnswer) {
    byAnswer.forEach((String answers, SubjectResults r) {
      print(
        '${'$style, $answers'.padRight(22)} ${[for (final s in SoulSubjectType.values) '${s.name} ${r.passes[s]} (${_n(r.fromActions[s])} + '
              '${_n(r.fromEvents[s])}; ${_n(r.fromEventsAt80[s])})'].join(' | ')} | ALL SIX ${r.passedAll}, '
        '${(r.subjectsPassed / count).toStringAsFixed(2)} a life',
      );
    });
  });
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
