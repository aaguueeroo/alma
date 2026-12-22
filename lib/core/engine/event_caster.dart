import 'package:alma/core/engine/event_text_resolver.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';

/// Fills an event's cast with the people of a life.
class EventCaster {
  const EventCaster();

  bool canCast(GameEvent event, LifeState state) =>
      _assign(event, state, (List<Relationship> people) => people) != null;

  /// The event as it happens in this life: who fills each slot, and their
  /// names in every text. Null when a slot can't be filled.
  GameEvent? cast(GameEvent event, LifeState state, SeededRandom rng) {
    final Map<String, Npc>? cast = _assign(event, state, rng.shuffled);
    if (cast == null) return null;
    String resolve(String text) => EventTextResolver.resolve(text, cast);
    String? resolveOptional(String? text) =>
        text == null ? null : resolve(text);
    return event.copyWith(
      title: resolve(event.title),
      description: resolve(event.description),
      castNpcIds: cast.map((String slot, Npc npc) => MapEntry(slot, npc.id)),
      choices: [
        for (final EventOption choice in event.choices)
          choice.copyWith(
            description: resolve(choice.description),
            outcomes: [
              for (final EventOutcome outcome in choice.outcomes)
                outcome.copyWith(
                  resultDialogText: resolveOptional(outcome.resultDialogText),
                  logMessage: resolveOptional(outcome.logMessage),
                ),
            ],
          ),
      ],
    );
  }

  /// A different person for each slot, or null when there is no way to fill
  /// them all. [order] decides who is tried first.
  Map<String, Npc>? _assign(
    GameEvent event,
    LifeState state,
    List<Relationship> Function(List<Relationship>) order,
  ) {
    final List<Relationship> people = state.knownRelationships
        .where((Relationship r) => r.isCurrent)
        .toList();
    final Map<String, String> remembered =
        state
            .eventUnlocks[event.triggerConditions.requiredUnlockEventId]
            ?.castNpcIds ??
        const {};
    final Map<String, Npc> cast = {};
    for (final String slot in event.cast.keys) {
      final String? npcId = remembered[slot];
      if (npcId == null) continue;
      final Relationship? person = people
          .where((Relationship r) => r.npc.id == npcId)
          .firstOrNull;
      if (person == null) return null;
      cast[slot] = person.npc;
    }
    final List<String> openSlots = event.cast.keys
        .where((String slot) => !cast.containsKey(slot))
        .toList();
    bool fillFrom(int index) {
      if (index == openSlots.length) return true;
      final String slot = openSlots[index];
      final Set<String> taken = cast.values.map((Npc n) => n.id).toSet();
      final List<Relationship> candidates = people
          .where((Relationship r) => !taken.contains(r.npc.id))
          .where((Relationship r) => _fits(r, event.cast[slot]!, state.age))
          .toList();
      for (final Relationship candidate in order(candidates)) {
        cast[slot] = candidate.npc;
        if (fillFrom(index + 1)) return true;
        cast.remove(slot);
      }
      return false;
    }

    return fillFrom(0) ? cast : null;
  }

  bool _fits(Relationship person, EventCastSlot slot, int playerAge) {
    return slot.relationshipTypeIds.contains(person.displayTypeId) &&
        _isWithin(person.value, slot.minValue, slot.maxValue) &&
        _isWithin(
          person.ageWhenPlayerIs(playerAge),
          slot.minAge,
          slot.maxAge,
        );
  }

  /// An unknown [value] is only within no limits at all.
  bool _isWithin(int? value, int? min, int? max) {
    if (min == null && max == null) return true;
    return value != null &&
        (min == null || value >= min) &&
        (max == null || value <= max);
  }
}
