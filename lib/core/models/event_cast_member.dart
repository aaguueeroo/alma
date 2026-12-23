/// What an event's texts say about one person.
class EventCastMember {
  const EventCastMember({
    required this.name,
    required this.role,
    required this.pronounSubject,
    required this.pronounObject,
    required this.pronounPossessive,
  });

  final String name;

  /// What they are to the player: "sister", "boss".
  final String role;
  final String pronounSubject;
  final String pronounObject;
  final String pronounPossessive;
}
