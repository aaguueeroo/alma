import 'package:alma/core/models/event_cast_member.dart';

/// Replaces the cast placeholders of an event's texts with real people:
/// `{slot}`, `{slot_role}`, `{slot_subject}`, `{slot_object}` and
/// `{slot_possessive}`. Placeholders of people not in the cast stay as they are.
class EventTextResolver {
  EventTextResolver._();

  static final RegExp _placeholder = RegExp(
    r'\{(\w+?)(?:_(role|subject|object|possessive))?\}',
  );

  /// True when what follows starts a sentence or a quoted sentence. After a
  /// quote that ends in ?, ! or … it can't tell a new sentence from who says it
  /// (`"Why?" he asked`), so the content test asks for the name there.
  static final RegExp _sentenceStart = RegExp(
    r'''(?:^|\n|[.!?…]["”'’)]*\s+|[:,]\s+(?=["“'‘]))["“'‘(]*$''',
  );

  static String resolve(String text, Map<String, EventCastMember> cast) {
    return text.replaceAllMapped(_placeholder, (Match match) {
      final EventCastMember? person = cast[match.group(1)];
      if (person == null) return match.group(0)!;
      final String word = switch (match.group(2)) {
        'role' => person.role,
        'subject' => person.pronounSubject,
        'object' => person.pronounObject,
        'possessive' => person.pronounPossessive,
        _ => person.name,
      };
      return _sentenceStart.hasMatch(text.substring(0, match.start))
          ? word[0].toUpperCase() + word.substring(1)
          : word;
    });
  }

  /// The cast slots a text names.
  static Set<String> slotsIn(String text) =>
      _placeholder.allMatches(text).map((Match m) => m.group(1)!).toSet();

  static String withoutPlaceholders(String text) =>
      text.replaceAll(_placeholder, '');
}
