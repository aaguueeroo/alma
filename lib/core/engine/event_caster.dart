import 'package:alma/core/engine/event_people.dart';
import 'package:alma/core/engine/event_text_resolver.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_member.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';

/// The person in each slot; null in the slots that bring someone new.
typedef _Assignment = Map<String, Relationship?>;

/// Fills an event's cast with the people of a life.
class EventCaster {
  const EventCaster({required this.people});

  final EventPeople people;

  /// Only looks: it brings nobody and uses no random numbers.
  bool canCast(GameEvent event, LifeState state) =>
      _assign(event, state, (List<Relationship> all) => all) != null;

  /// The life with [event] waiting for the player's choice: who fills each
  /// slot, their names in every text, and the new people it brings. Null when
  /// a slot can't be filled.
  LifeState? cast(GameEvent event, LifeState state, SeededRandom rng) {
    final _Assignment? assignment = _assign(event, state, rng.shuffled);
    if (assignment == null) return null;
    LifeState newState = state;
    final Map<String, Relationship> cast = {};
    for (final MapEntry(key: name, value: slot) in event.cast.entries) {
      Relationship? person = assignment[name];
      if (person == null) {
        (newState, person) = people.bringForSlot(
          slot,
          newState,
          rng,
          jobIds: event.triggerConditions.requiredJobIds ?? const [],
        );
      }
      cast[name] = person;
    }
    return newState.copyWith(pendingEvent: _withCast(event, cast));
  }

  /// [outcome] with the names of [cast] in its texts.
  EventOutcome nameIn(EventOutcome outcome, Map<String, Relationship> cast) {
    final Map<String, EventCastMember> members = cast.map(
      (String slot, Relationship r) => MapEntry(slot, people.describe(r)),
    );
    String? resolve(String? text) =>
        text == null ? null : EventTextResolver.resolve(text, members);
    return outcome.copyWith(
      resultDialogText: resolve(outcome.resultDialogText),
      logMessage: resolve(outcome.logMessage),
    );
  }

  GameEvent _withCast(GameEvent event, Map<String, Relationship> cast) {
    final Map<String, EventCastMember> members = cast.map(
      (String slot, Relationship r) => MapEntry(slot, people.describe(r)),
    );
    String resolve(String text) => EventTextResolver.resolve(text, members);
    return event.copyWith(
      title: resolve(event.title),
      description: resolve(event.description),
      castNpcIds: cast.map(
        (String slot, Relationship r) => MapEntry(slot, r.npc.id),
      ),
      choices: [
        for (final EventOption choice in event.choices)
          choice.copyWith(
            description: resolve(choice.description),
            outcomes: [
              for (final EventOutcome outcome in choice.outcomes)
                nameIn(outcome, cast),
            ],
          ),
      ],
    );
  }

  /// A different person for each slot, with as few new people as possible, or
  /// null when there is no way to fill them all. [order] decides who is tried
  /// first.
  _Assignment? _assign(
    GameEvent event,
    LifeState state,
    List<Relationship> Function(List<Relationship>) order,
  ) {
    final List<Relationship> known = state.knownRelationships
        .where((Relationship r) => r.isCurrent)
        .toList();
    final Map<String, String> remembered =
        state
            .eventUnlocks[event.triggerConditions.requiredUnlockEventId]
            ?.castNpcIds ??
        const {};
    final _Assignment cast = {};
    for (final String slot in event.cast.keys) {
      final String? npcId = remembered[slot];
      if (npcId == null) continue;
      final Relationship? person = known
          .where((Relationship r) => r.npc.id == npcId)
          .firstOrNull;
      if (person == null || !_stillFits(person, event.cast[slot]!, state.age)) {
        return null;
      }
      cast[slot] = person;
    }
    final List<String> openSlots = event.cast.keys
        .where((String slot) => !cast.containsKey(slot))
        .toList();
    bool fillFrom(int index, int newPeopleLeft) {
      if (index == openSlots.length) return true;
      final String name = openSlots[index];
      final EventCastSlot slot = event.cast[name]!;
      final Set<String?> taken = cast.values.map((r) => r?.npc.id).toSet();
      final List<Relationship> candidates = known
          .where((Relationship r) => !taken.contains(r.npc.id))
          .where((Relationship r) => _fits(r, slot, state.age))
          .toList();
      final bool canBringSomeone =
          newPeopleLeft > 0 &&
          people.canAppear(
            slot,
            state,
            alreadyComing: [
              for (final MapEntry(key: other, value: person) in cast.entries)
                if (person == null)
                  event.cast[other]!.relationshipTypeIds.first,
            ],
          );
      for (final Relationship? choice in [
        ...order(candidates),
        if (canBringSomeone) null,
      ]) {
        cast[name] = choice;
        final int left = newPeopleLeft - (choice == null ? 1 : 0);
        if (fillFrom(index + 1, left)) return true;
        cast.remove(name);
      }
      return false;
    }

    final int mostNewPeople = openSlots
        .where((String slot) => event.cast[slot]!.createIfMissing)
        .length;
    for (int newPeople = 0; newPeople <= mostNewPeople; newPeople++) {
      if (fillFrom(0, newPeople)) return cast;
    }
    return null;
  }

  bool _fits(Relationship person, EventCastSlot slot, int playerAge) =>
      slot.relationshipTypeIds.contains(person.displayTypeId) &&
      _isWithinLimits(person, slot, playerAge);

  /// For someone the unlocking event chose: a slot without types takes them
  /// whatever they are to the player now.
  bool _stillFits(Relationship person, EventCastSlot slot, int playerAge) =>
      slot.relationshipTypeIds.isEmpty
      ? _isWithinLimits(person, slot, playerAge)
      : _fits(person, slot, playerAge);

  bool _isWithinLimits(
    Relationship person,
    EventCastSlot slot,
    int playerAge,
  ) =>
      slot.acceptsValue(person.value) &&
      slot.acceptsAge(person.ageWhenPlayerIs(playerAge)) &&
      slot.acceptsCohabiting(person.cohabiting);
}
