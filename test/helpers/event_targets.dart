import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';

import 'asset_files.dart';
import 'event_answers.dart';
import 'life_record.dart';
import 'life_simulator.dart';
import 'life_statistics.dart';
import 'parallel_lives.dart';
import 'play_style.dart';

/// The name of the run without events in [playEveryAnswer].
const String kWithoutEvents = 'no events';

/// The first [count] lives of each way of answering events, and without them.
Future<Map<String, SubjectResults>> playEveryAnswer(
  int count, {
  String style = kOrdinary,
  EventContent Function() readEvents = readEventContent,
  double eventChance = kBaseEventChance,
}) async => {
  for (final String way in [kWithoutEvents, ...kEventAnswers.keys])
    way: SubjectResults(
      await playInParallel(
        count,
        (LifeSimulator game, int seed) => LifeSubjects(
          game.play(
            seed,
            style: kPlayStyles[style],
            answers: kEventAnswers[way] ?? answerAtRandom,
          ),
        ),
        readEvents: way == kWithoutEvents ? () => kNoEvents : readEvents,
        eventChance: eventChance,
      ),
    ),
};

/// One target of docs/features/events/life-events.md and what the lives give.
class EventTarget {
  EventTarget.atLeast(this.name, this.value, double limit)
    : isMet = value >= limit,
      isNearlyMet = value >= limit * (1 - _margin);
  EventTarget.atMost(
    this.name,
    this.value,
    double limit, {
    double margin = _margin,
  }) : isMet = value <= limit,
       isNearlyMet = value <= limit * (1 + margin);

  /// What luck can move in a few hundred lives.
  static const double _margin = 0.1;

  final String name;
  final double value;
  final bool isMet;
  final bool isNearlyMet;

  @override
  String toString() =>
      '${isMet ? 'ok  ' : 'MISS'} $name: ${value.toStringAsFixed(2)}';
}

/// The lives [watchLife] saw of one way of playing.
typedef WatchedStyle = List<WatchedLife>;

/// The first [count] lives of each of the players who do more or less.
Future<Map<String, WatchedStyle>> watchEveryPlayer(
  int count, {
  EventContent Function() readEvents = readEventContent,
  double eventChance = kBaseEventChance,
}) async => {
  for (final String style in [kOrdinary, kModerate, kQuiet])
    style: await playInParallel(
      count,
      (LifeSimulator game, int seed) => watchLife(game, seed, style: style),
      readEvents: readEvents,
      eventChance: eventChance,
    ),
};

/// [watched] comes from [watchEveryPlayer]; [ordinary] and [moderate] from
/// [playEveryAnswer] with those styles.
List<EventTarget> checkTargets(
  Map<String, WatchedStyle> watched,
  List<GameEvent> events, {
  required Map<String, SubjectResults> ordinary,
  required Map<String, SubjectResults> moderate,
}) {
  final int count = watched[kOrdinary]!.length;
  return [
    for (final MapEntry(key: style, value: lives) in watched.entries)
      ..._amountTargets(style, [for (final WatchedLife w in lives) w.life]),
    ..._pacingTargets([for (final w in watched[kOrdinary]!) w.life]),
    ..._storyTargets(watched[kOrdinary]!, events),
    for (final String style in [kOrdinary, kModerate])
      _mostCommonTarget(style, watched[style]!, events),
    ..._subjectTargets(kOrdinary, ordinary, count),
    ..._subjectTargets(kModerate, moderate, count),
  ];
}

/// However much the player does, a life gets a similar number of events. Few
/// lives of the quiet player reach 80, too few to measure the share of them
/// inside a range, so their average has a floor instead. The real one is about
/// 39: a lower one means that the year stopped making up for the missing actions.
Iterable<EventTarget> _amountTargets(
  String style,
  List<LifeRecord> lives,
) sync* {
  final Iterable<int> counts = lives
      .where((LifeRecord l) => l.livedTo(80))
      .map((LifeRecord l) => l.events.length);
  if (style == kQuiet) {
    yield EventTarget.atLeast(
      '$style: events in the lives reaching 80, at least 33',
      average(counts),
      33,
    );
  } else {
    yield EventTarget.atLeast(
      '$style: lives reaching 80 with 30 to 55 events, 9 in 10',
      share(counts, (int n) => n >= 30 && n <= 55),
      0.9,
    );
  }
  for (final (int decade, double? events) in eventsPerDecade(
    lives,
  ).take(8).indexed) {
    yield EventTarget.atLeast(
      '$style: events in the ${decade}0s, at least 2',
      events ?? 0,
      2,
    );
  }
}

Iterable<EventTarget> _pacingTargets(List<LifeRecord> lives) sync* {
  yield EventTarget.atMost(
    'events two lives share, at most 70%',
    sharedEvents(lives),
    0.7,
  );
  final double followUps = share(eventsBetween(lives), isFollowUp);
  yield EventTarget.atLeast('follow-ups, at least a quarter', followUps, 0.25);
  yield EventTarget.atMost('follow-ups, at most a half', followUps, 0.5);
  yield EventTarget.atLeast(
    'not follow-ups between 30 and 55, at least a third',
    1 - share(eventsBetween(lives, 30, 55), isFollowUp),
    1 / 3,
  );
}

Iterable<EventTarget> _storyTargets(
  WatchedStyle watched,
  List<GameEvent> events,
) sync* {
  final FollowUpResult followUps = FollowUpResult();
  followUpResults(watched, events).values.forEach(followUps.add);
  yield EventTarget.atLeast(
    'story follow-ups that come within $kFollowUpYears years, 8 in 10',
    followUps.fitted == 0 ? 0 : followUps.happened / followUps.fitted,
    0.8,
  );
  for (final (Milestone milestone, int age, double limit) in [
    (Milestone.partner, 60, 0.8),
    (Milestone.wedding, 60, 0.5),
    (Milestone.child, 60, 0.4),
    (Milestone.grandchild, 75, 0.2),
  ]) {
    yield EventTarget.atLeast(
      'lives reaching $age with a ${milestone.name}, ${(limit * 100).round()}%',
      milestone.shareBy(age, watched),
      limit,
    );
  }
  for (final String type in ['situationship', 'fiance']) {
    yield EventTarget.atMost(
      'lives with the same $type for more than 10 years, 3%',
      share(watched, (w) => (w.witness.longestAsType[type] ?? 0) > 10),
      0.03,
    );
  }
}

EventTarget _mostCommonTarget(
  String style,
  WatchedStyle watched,
  List<GameEvent> events,
) {
  final Iterable<EventShare> common = events
      .where((GameEvent e) => !isFollowUp(e))
      .map((GameEvent e) => EventShare(e, watched));
  return EventTarget.atMost(
    '$style: lives with the most common base event, a third',
    common.map((EventShare e) => e.ofAll).fold(0, (a, b) => a > b ? a : b),
    // The most common of many: with this many lives, luck alone lifts it, so
    // the limit has its own margin, of three standard deviations.
    1 / 3 + 3 * sqrt(2 / 9 / watched.length),
    margin: 0,
  );
}

Iterable<EventTarget> _subjectTargets(
  String style,
  Map<String, SubjectResults> subjects,
  int lives,
) sync* {
  final SubjectResults without = subjects[kWithoutEvents]!;
  final SubjectResults random = subjects['random']!;
  yield EventTarget.atMost(
    '$style: all six subjects, answering at random, 1 life in 50',
    random.passedAll / lives,
    1 / 50,
  );
  yield EventTarget.atMost(
    '$style: subjects a life passes more than without events, 0.7',
    (random.subjectsPassed - without.subjectsPassed) / lives,
    0.7,
  );
  for (final SoulSubjectType s in SoulSubjectType.values) {
    yield EventTarget.atMost(
      '$style: ${s.name} from events at random, a third of its threshold',
      random.fromEvents[s]! / subjectThreshold(s),
      1 / 3,
    );
    yield EventTarget.atLeast(
      '$style: ${s.name} from events leaning to it, a quarter of its threshold',
      subjects[s.name]!.fromEventsAt80[s]! / subjectThreshold(s),
      0.25,
    );
  }
  yield EventTarget.atMost(
    '$style: all six subjects, choosing for all of them, 1 life in 4',
    subjects['balanced']!.passedAll / lives,
    1 / 4,
  );
}
