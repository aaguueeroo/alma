import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/models/enums/event_appearance_requirement.dart';
import 'package:alma/core/models/enums/pronoun.dart';
import 'package:alma/core/models/event_cast_member.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/relationship_event_appearance.dart';

/// What events need from the social engine: bringing people into a life and
/// saying who they are.
class EventPeople {
  const EventPeople({required this.socialEngine});

  final SocialEngine socialEngine;

  /// Whether an event may bring someone new for [slot]. [alreadyComing] are
  /// the types of the people the same event is already bringing.
  bool canAppear(
    EventCastSlot slot,
    LifeState state, {
    Iterable<String> alreadyComing = const [],
  }) {
    final String? typeId = slot.relationshipTypeIds.firstOrNull;
    if (!slot.createIfMissing || typeId == null) return false;
    final RelationshipEventAppearance? appearance = socialEngine
        .getSubtype(typeId)
        ?.eventAppearance;
    if (appearance == null) return false;
    final bool meetsRequirement = switch (appearance.requires) {
      EventAppearanceRequirement.enrollment =>
        state.educationState?.currentEnrollment?.isActive ?? false,
      EventAppearanceRequirement.employment =>
        state.workState?.currentEmployments.isNotEmpty ?? false,
      null => true,
    };
    if (!meetsRequirement) return false;
    final int? max = appearance.maxInLife;
    if (max == null) return true;
    final int count =
        state.knownRelationships
            .where((Relationship r) => r.displayTypeId == typeId)
            .length +
        alreadyComing.where((String id) => id == typeId).length;
    return count < max;
  }

  /// Someone new for a slot nobody fits.
  (LifeState, Relationship) bringForSlot(
    EventCastSlot slot,
    LifeState state,
    SeededRandom rng,
  ) => socialEngine.meetPerson(
    state,
    slot.relationshipTypeIds.first,
    rng,
    minAge: slot.minAge,
    maxAge: slot.maxAge,
  );

  /// Someone new who comes with an outcome. The outcome's own log line tells
  /// how they came, so there is no other.
  (LifeState, Relationship) bringForOutcome(
    EventNewPerson person,
    LifeState state,
    SeededRandom rng,
  ) => socialEngine.meetPerson(
    state,
    person.relationshipTypeId,
    rng,
    age: person.age,
    announce: false,
  );

  EventCastMember describe(Relationship person) {
    final Pronoun pronoun = person.npc.effectivePronoun;
    return EventCastMember(
      name: person.npc.firstName,
      role: socialEngine.roleOf(person),
      pronounSubject: pronoun.subjectForm,
      pronounObject: pronoun.objectForm,
      pronounPossessive: pronoun.possessiveForm,
    );
  }
}
