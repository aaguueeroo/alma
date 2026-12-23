import 'package:alma/app/constants/time_constants.dart';
import 'package:alma/core/models/education/education_level.dart';
import 'package:alma/core/models/education/education_program.dart';
import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/enums/npc_role.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/social_state.dart';

LifeState buildLifeState({
  int age = 25,
  int year = 1,
  List<Relationship> people = const [],
}) {
  return LifeState(
    currentYear: year,
    age: age,
    health: 80,
    money: 100,
    timeRemaining: kDaysPerYear,
    skills: const SkillSet(),
    traits: [],
    habits: [],
    relationships: people,
    sections: [],
    hiddenMetrics: const HiddenMetrics(),
    socialState: SocialState(relationships: people),
  );
}

Relationship buildPerson(
  String name, {
  String type = 'friend',
  int value = 50,
  Gender gender = Gender.female,
  int? age,
  int? metAt,
}) {
  return Relationship(
    npc: Npc(
      id: 'npc_$name',
      name: name,
      role: NpcRole.friend,
      gender: gender,
      age: age,
    ),
    relationshipTypeId: type,
    value: value,
    metAt: metAt,
  );
}

const EducationProgram kProgram = EducationProgram(
  id: 'program',
  level: EducationLevel.university,
  name: 'Law',
  description: 'Four years of law.',
);

const EventCastSlot kFriendSlot = EventCastSlot(
  relationshipTypeIds: ['friend', 'best_friend'],
);

/// An event with one choice, that always happens when it is eligible.
GameEvent buildEvent({
  String id = 'event',
  String description = 'A scene.',
  EventTriggerConditions conditions = const EventTriggerConditions(),
  Map<String, EventCastSlot> cast = const {},
  EventConsequences consequences = const EventConsequences(),
  String logMessage = 'You chose.',
  List<EventOutcome>? outcomes,
}) {
  return GameEvent(
    id: id,
    title: 'Title of $id',
    description: description,
    triggerConditions: conditions,
    cast: cast,
    choices: [
      EventOption(
        description: 'Choose.',
        outcomes:
            outcomes ??
            [EventOutcome(logMessage: logMessage, consequences: consequences)],
      ),
    ],
  );
}
