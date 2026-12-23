import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';

import '../test/helpers/asset_files.dart';
import '../test/helpers/life_simulator.dart';
import '../test/helpers/life_statistics.dart';
import '../test/helpers/parallel_lives.dart';
import '../test/helpers/play_style.dart';
import 'command_options.dart';

/// Proposes the `baseChance` of every base event (the ones no other event
/// unlocks), from simulated lives, so that each happens in the share of the
/// lives it wants, whether the player does a lot or half as much ([_styles]).
/// It prints the changes; with `--write yes` it also makes them in the files,
/// touching nothing else.
///
///     dart run tool/calibrate_events.dart [--content assets/data]
///         [--write yes] [--source <folder>] [--rounds 8] [--lives 600]
///         [--event-chance <chance>]
///
/// The shares are in tool/event_shares.json. `--source` is where to write when
/// the events played are a converted copy of other files.
Future<void> main(List<String> arguments) async {
  final CommandOptions options = CommandOptions(arguments, {
    'content',
    'source',
    'write',
    'rounds',
    'lives',
    'event-chance',
  });
  final String folder = options['content'] ?? kGameContent;
  final EventContent content = readEventContent(folder);
  final Map<String, _Wanted> wanted = _wantedShares(content);
  final Map<String, double> original = {
    for (final GameEvent e in [...content.life, ...content.health])
      if (wanted.containsKey(e.id)) e.id: e.triggerConditions.baseChance,
  };
  final int lives = int.parse(options['lives'] ?? '600');
  Map<String, double> chances = original;
  late Map<String, _Counts> counts;
  for (int round = 0; round < int.parse(options['rounds'] ?? '8'); round++) {
    counts = await _play(
      folder,
      chances,
      lives,
      double.parse(options['event-chance'] ?? '$kBaseEventChance'),
    );
    chances = {
      for (final MapEntry(key: id, value: chance) in chances.entries)
        id: _nextChance(chance, counts[id]!, wanted[id]!, lives),
    };
  }
  print(
    'event, chance before > after; of the lives where it is possible, the share '
    'wanted and the one in the last round',
  );
  for (final MapEntry(key: id, value: chance) in chances.entries) {
    final _Counts c = counts[id]!;
    print(
      '${id.padRight(32)} ${original[id]} > $chance  '
      '${_percent(_wantedOfPossible(wanted[id]!, c, lives))} ${_percent(c.share)} of ${c.possible}'
      '${c.possible < _enoughLives ? '  too few lives to tell' : ''}'
      '${chance == _mostChance ? '  at the most a chance can be' : ''}',
    );
  }
  if (options['write'] != 'yes') return;
  final String target = options['source'] ?? folder;
  for (final String path in [
    ...lifeEventFiles(target),
    healthEventsFile(target),
  ]) {
    final File file = File(path);
    file.writeAsStringSync(_withChances(file.readAsStringSync(), chances));
  }
}

/// An event may be more common with one way of playing: what counts is the one
/// where it is the most.
const List<String> _styles = [kOrdinary, kModerate];

/// With fewer lives where it is possible, luck decides the share.
const int _enoughLives = 20;
const double _leastChance = 0.0005;
const double _mostChance = 0.9;

/// A share of all the lives, never over [mostOfPossible] of the ones where the
/// event is possible.
typedef _Wanted = ({double ofAll, double mostOfPossible});

double _wantedOfPossible(_Wanted wanted, _Counts counts, int lives) =>
    counts.possible == 0
    ? wanted.mostOfPossible
    : min(wanted.ofAll * lives / counts.possible, wanted.mostOfPossible);

typedef _Counts = ({int happened, int possible, double share});

String _percent(double value) => '${(value * 100).round()}%';

/// What each base event wants: its own share in the file, or the one of its kind.
/// The usual ones want a share of all lives, so one that few lives can have is
/// more common among them; the grave ones only a share of the lives they fit.
Map<String, _Wanted> _wantedShares(EventContent content) {
  final Map<String, dynamic> file = readJsonMap('tool/event_shares.json');
  double kind(String name) => (file[name] as num).toDouble();
  _Wanted grave(double share) => (ofAll: 1, mostOfPossible: share);
  final Map<String, dynamic> own = file['events'] as Map<String, dynamic>;
  final Set<String> health = {for (final e in content.health) e.id};
  final List<GameEvent> base = [
    for (final GameEvent e in [...content.life, ...content.health])
      if (!isFollowUp(e)) e,
  ];
  // The scenes of one person's death share the lives where they die.
  final Map<String, int> deathScenes = {};
  for (final String who in base.map(_alwaysKills).nonNulls) {
    deathScenes[who] = (deathScenes[who] ?? 0) + 1;
  }
  final Map<String, _Wanted> wanted = {
    for (final GameEvent e in base)
      e.id: switch ((own[e.id], _alwaysKills(e))) {
        (final num share, _) => grave(share.toDouble()),
        (_, final String who) => grave(
          min(kind('deathScene'), kind('death') / deathScenes[who]!),
        ),
        _ when health.contains(e.id) => grave(kind('health')),
        _ when _canKill(e) => grave(kind('hard')),
        _ => (
          ofAll: kind(_bringsPeople(e) ? 'newPerson' : 'usual'),
          mostOfPossible: 0.5,
        ),
      },
  };
  final Iterable<String> unknown = own.keys.where(
    (String id) => !wanted.containsKey(id),
  );
  if (unknown.isNotEmpty) print('Not base events: ${unknown.join(', ')}');
  return wanted;
}

Iterable<EventOutcome> _outcomesOf(GameEvent event) =>
    event.choices.expand((EventOption c) => c.outcomes);

/// Whether it can bring someone new who doesn't become a partner. Everyone who
/// enters a life stays for decades and gives the player more to do, which passes
/// subjects more than the events themselves, so these are less common. Partners
/// are what a life can't do without.
bool _bringsPeople(GameEvent event) {
  final Set<String> loves = {
    ...Milestone.situationship.typeIds,
    ...Milestone.partner.typeIds,
  };
  return event.cast.values.any((slot) => slot.createIfMissing) &&
      !_outcomesOf(event).any(
        (o) => o.consequences.relationshipTypeChanges.values.any(
          loves.contains,
        ),
      );
}

bool _canKill(GameEvent event) => _outcomesOf(event).any(
  (o) => o.consequences.causesDeath || o.consequences.castDeaths.isNotEmpty,
);

/// The type of the person who dies whatever the player does.
String? _alwaysKills(GameEvent event) {
  for (final MapEntry(key: slot, value: person) in event.cast.entries) {
    final bool dies = _outcomesOf(
      event,
    ).every((o) => o.consequences.castDeaths.contains(slot));
    if (dies) return person.relationshipTypeIds.firstOrNull;
  }
  return null;
}

Future<Map<String, _Counts>> _play(
  String folder,
  Map<String, double> chances,
  int lives,
  double eventChance,
) async {
  final List<Map<String, _Counts>> byStyle = [
    for (final String style in _styles)
      await _playStyle(folder, chances, lives, eventChance, style),
  ];
  return {
    for (final String id in chances.keys)
      id: byStyle
          .map((counts) => counts[id]!)
          .reduce((a, b) => a.happened >= b.happened ? a : b),
  };
}

Future<Map<String, _Counts>> _playStyle(
  String folder,
  Map<String, double> chances,
  int lives,
  double eventChance,
  String style,
) async {
  final List<(Set<String>, Set<String>)> played = await playInParallel(
    lives,
    (LifeSimulator game, int seed) {
      final WatchedLife watched = watchLife(game, seed, style: style);
      return (watched.happened, watched.possible);
    },
    readEvents: () {
      final EventContent content = readEventContent(folder);
      List<GameEvent> tuned(List<GameEvent> events) => [
        for (final GameEvent e in events)
          e.copyWith.triggerConditions(
            baseChance: chances[e.id] ?? e.triggerConditions.baseChance,
          ),
      ];
      return (life: tuned(content.life), health: tuned(content.health));
    },
    eventChance: eventChance,
  );
  return {
    for (final String id in chances.keys)
      id: () {
        final int happened = played.where((p) => p.$1.contains(id)).length;
        final int possible = played.where((p) => p.$2.contains(id)).length;
        return (
          happened: happened,
          possible: possible,
          share: possible == 0 ? 0.0 : happened / possible,
        );
      }(),
  };
}

/// As if a life rolled the chance many times: the share that never got the
/// event falls with the chance as an exponential.
double _nextChance(double chance, _Counts counts, _Wanted wanted, int lives) {
  if (counts.possible < _enoughLives) return chance;
  final double seen = counts.share.clamp(0.5 / counts.possible, 0.99);
  final double step =
      (log(1 - _wantedOfPossible(wanted, counts, lives)) / log(1 - seen)).clamp(
        0.4,
        2.5,
      );
  // Half the way at a time: every event also takes room from the others.
  final double next = (chance * sqrt(step)).clamp(_leastChance, _mostChance);
  return double.parse(next.toStringAsFixed(4));
}

/// [text], a file of events, with the new chances and nothing else changed.
String _withChances(String text, Map<String, double> chances) {
  String result = text;
  final Set<String> here = {
    for (final dynamic event in jsonDecode(text) as List<dynamic>)
      (event as Map<String, dynamic>)['id'] as String,
  };
  for (final String id in here.where(chances.containsKey)) {
    final int start = RegExp('"id"\\s*:\\s*"$id"').firstMatch(result)!.start;
    final RegExpMatch chance = RegExp(
      r'("baseChance"\s*:\s*)[0-9.]+',
    ).allMatches(result, start).first;
    result = result.replaceRange(
      chance.start,
      chance.end,
      '${chance.group(1)}${chances[id]}',
    );
  }
  for (final dynamic event in jsonDecode(result) as List<dynamic>) {
    final String id = (event as Map<String, dynamic>)['id'] as String;
    final Object? written = (event['triggerConditions'] as Map)['baseChance'];
    if (chances.containsKey(id) && written != chances[id]) {
      throw StateError('$id: could not write its chance');
    }
  }
  return result;
}
