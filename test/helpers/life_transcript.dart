import 'package:alma/app/utils/log_message_resolver.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/game_log.dart';
import 'package:alma/core/models/social/life_relationships.dart';

import 'life_record.dart';

/// A life as text, one line per log entry with the age. An event is written as
/// the player reads it: the scene, the choices with the one taken marked, the
/// result and, last, the entry of the log.
String transcribe(LifeRecord life) {
  int next = 0;
  final StringBuffer text = StringBuffer(
    'Life ${life.seed}, ${life.country}. ${life.end.age} years, '
    '${life.events.length} events. ${life.end.causeOfDeath ?? 'Alive'}.\n\n',
  );
  for (final GameLog log in life.end.logs) {
    text.write('${'${log.age}'.padLeft(3)}  ');
    final LivedEvent? lived = next < life.events.length
        ? life.events[next]
        : null;
    if (lived != null && log.tags.contains('event:${lived.event.id}')) {
      next++;
      final (age: _, :event, :choiceIndex, :outcome) = lived;
      text.writeln('** ${event.title} **');
      text.writeln('     ${event.description}');
      for (final (int i, EventOption choice) in event.choices.indexed) {
        text.writeln(
          '     ${i == choiceIndex ? '>' : '-'} ${choice.description}',
        );
      }
      text.writeln('     = ${outcome.resultDialogText ?? ''}');
      text.write('     log: ');
    }
    text.writeln(
      resolveLogMessage(
        log.message,
        life.end.knownRelationships,
        null,
      ).replaceAll('\n', ' '),
    );
  }
  return text.toString();
}
