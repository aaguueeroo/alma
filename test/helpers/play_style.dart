import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/moral_impact.dart';

/// Decides whether a simulated player performs an offered action, given the
/// moral impacts written on it in the JSON data.
typedef PlayStyle =
    bool Function(List<MoralImpactTemplate> impacts, SeededRandom rng);

/// The ways of playing the simulations share. [kOrdinaryStyle] is the one the
/// pacing of the events is measured with.
final Map<String, PlayStyle> kPlayStyles = <String, PlayStyle>{
  'virtuous': (impacts, rng) => _isGood(impacts),
  'ordinary': (impacts, rng) =>
      _isBad(impacts) ? rng.chance(0.15) : rng.chance(0.5),
  'careless': (impacts, rng) => rng.chance(0.3),
  'vicious': (impacts, rng) => _isBad(impacts),
  'idle': (impacts, rng) => false,
};

const String kOrdinary = 'ordinary';
final PlayStyle kOrdinaryStyle = kPlayStyles[kOrdinary]!;

bool _isGood(List<MoralImpactTemplate> impacts) =>
    impacts.isNotEmpty && impacts.every((t) => t.weight > 0);

bool _isBad(List<MoralImpactTemplate> impacts) =>
    impacts.any((t) => t.weight < 0);
