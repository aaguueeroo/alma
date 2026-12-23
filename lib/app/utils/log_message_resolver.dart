import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/social/relationship.dart';

/// Placeholder format in stored messages: {npc:ID}, {npc:ID:subject},
/// {npc:ID:possessive}, {npc:ID:name}. When displaying: if ID == contextNpcId
/// use pronoun form (them/they/their), except for `name`; else use alias ?? name.
String resolveLogMessage(
  String message,
  List<Relationship> relationships,
  String? contextNpcId,
) {
  final RegExp pattern = RegExp(r'\{npc:([^}:]+)(?::(subject|possessive|name))?\}');
  return message.replaceAllMapped(pattern, (Match match) {
    final String npcId = match.group(1)!;
    final String? form = match.group(2);
    final List<Relationship> found = relationships
        .where((Relationship r) => r.npc.id == npcId)
        .toList();
    if (found.isEmpty) return 'someone';
    final Npc npc = found.first.npc;
    final String displayName = npc.displayName;
    if (npcId == contextNpcId && form != 'name') {
      switch (form) {
        case 'subject':
          return npc.effectivePronoun.subjectForm;
        case 'possessive':
          return npc.effectivePronoun.possessiveForm;
        default:
          return npc.effectivePronoun.objectForm;
      }
    }
    return displayName;
  });
}
