import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';

/// An event of a simulated life: what the player chose and how it went.
typedef LivedEvent = ({
  int age,
  GameEvent event,
  int choiceIndex,
  EventOutcome outcome,
});

/// A whole simulated life.
class LifeRecord {
  const LifeRecord({
    required this.seed,
    required this.country,
    required this.years,
    required this.events,
    required this.actionCount,
    required this.end,
  });

  final int seed;
  final String country;

  /// The life at the start of each year, by age.
  final List<LifeState> years;
  final List<LivedEvent> events;

  /// Actions that take time; the Health tab's don't.
  final int actionCount;
  final LifeState end;

  bool livedTo(int age) => end.age >= age;
}
