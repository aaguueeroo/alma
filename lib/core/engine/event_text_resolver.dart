import 'package:alma/core/models/npc.dart';

/// Replaces the cast placeholders of an event's texts with real people:
/// `{slot}`, `{slot_subject}`, `{slot_object}` and `{slot_possessive}`.
class EventTextResolver {
  EventTextResolver._();

  static final RegExp _placeholder = RegExp(
    r'\{(\w+?)(?:_(subject|object|possessive))?\}',
  );

  /// True when what follows starts a sentence or a quoted sentence.
  static final RegExp _sentenceStart = RegExp(
    r'''(?:^|["“]|[.!?…]["”'’)]*\s+|\n)["“'‘(]*$''',
  );

  static String resolve(String text, Map<String, Npc> cast) {
    return text.replaceAllMapped(_placeholder, (Match match) {
      final Npc? npc = cast[match.group(1)];
      if (npc == null) return match.group(0)!;
      final String? pronoun = switch (match.group(2)) {
        'subject' => npc.effectivePronoun.subjectForm,
        'object' => npc.effectivePronoun.objectForm,
        'possessive' => npc.effectivePronoun.possessiveForm,
        _ => null,
      };
      if (pronoun == null) return npc.displayName;
      return _sentenceStart.hasMatch(text.substring(0, match.start))
          ? pronoun[0].toUpperCase() + pronoun.substring(1)
          : pronoun;
    });
  }

  /// The cast slots a text names.
  static Set<String> slotsIn(String text) =>
      _placeholder.allMatches(text).map((Match m) => m.group(1)!).toSet();

  static String withoutPlaceholders(String text) =>
      text.replaceAll(_placeholder, '');
}
