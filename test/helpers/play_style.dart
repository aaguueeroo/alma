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
  kOrdinary: _ordinary(1),
  kModerate: _ordinary(0.45),
  kQuiet: _ordinary(0.17),
  'careless': (impacts, rng) => rng.chance(0.3),
  'vicious': (impacts, rng) => _isBad(impacts),
  'idle': (impacts, rng) => false,
};

/// Three players who choose alike and do more or less: about 18, 8 and 3
/// actions a year.
const String kOrdinary = 'ordinary';
const String kModerate = 'moderate';
const String kQuiet = 'quiet';

final PlayStyle kOrdinaryStyle = kPlayStyles[kOrdinary]!;

PlayStyle _ordinary(double activity) =>
    (impacts, rng) => rng.chance((_isBad(impacts) ? 0.15 : 0.5) * activity);

bool _isGood(List<MoralImpactTemplate> impacts) =>
    impacts.isNotEmpty && impacts.every((t) => t.weight > 0);

bool _isBad(List<MoralImpactTemplate> impacts) =>
    impacts.any((t) => t.weight < 0);
