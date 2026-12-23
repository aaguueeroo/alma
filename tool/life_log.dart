import 'dart:io';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/life_template.dart';

import '../test/helpers/asset_files.dart';
import '../test/helpers/event_answers.dart';
import '../test/helpers/life_simulator.dart';
import '../test/helpers/life_transcript.dart';
import '../test/helpers/play_style.dart';
import 'command_options.dart';

/// Plays one life and writes it as text, one line per log entry, to read it
/// from start to end.
///
///     dart run tool/life_log.dart --seed 7 [--country Japan|Brazil|UK]
///         [--answers random|compassion|...|balanced]
///         [--style ordinary|virtuous|careless|vicious|idle]
///         [--content assets/data] [--event-chance <chance>] [--out life.txt]
void main(List<String> arguments) {
  final CommandOptions options = CommandOptions(arguments, {
    'seed',
    'country',
    'answers',
    'style',
    'content',
    'event-chance',
    'out',
  });
  T choose<T>(String option, String fallback, Map<String, T> values) {
    final String name = options[option] ?? fallback;
    if (values[name] case final T value) return value;
    stderr.writeln('--$option is one of: ${values.keys.join(', ')}');
    exit(64);
  }

  final LifeSimulator game = LifeSimulator(
    eventChance: double.parse(options['event-chance'] ?? '$kBaseEventChance'),
    events: readEventContent(options['content'] ?? kGameContent),
  );
  final int seed = int.parse(options['seed'] ?? '1');
  final Map<String, LifeTemplate> byCountry = {
    for (final LifeTemplate t in game.templates) t.country: t,
  };
  final String text = transcribe(
    game.play(
      seed,
      template: options['country'] == null
          ? null
          : choose('country', '', byCountry),
      answers: choose('answers', 'random', kEventAnswers),
      style: choose('style', 'ordinary', kPlayStyles),
    ),
  );
  final String? path = options['out'];
  path == null ? stdout.write(text) : File(path).writeAsStringSync(text);
}
