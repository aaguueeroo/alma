import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/name_repository.dart';
import 'package:alma/core/models/enums/npc_role.dart';
import 'package:alma/core/models/enums/trait_type.dart';
import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/enums/pronoun.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';

/// From the youngest to the oldest, both included.
typedef AgeRange = ({int min, int max});

class NpcFactory {
  NpcFactory();

  static const Uuid _uuid = Uuid();
  final Map<String, NameRepository> _nameRepos = {};

  void loadNameRepository(NameRepository repo) {
    _nameRepos[repo.country] = repo;
  }

  NameRepository? getNameRepository(String country) {
    return _nameRepos[country] ?? _nameRepos['default'];
  }

  Npc generateNpc({
    required SeededRandom rng,
    required String country,
    required String relationshipTypeId,
    int? playerAge,
    int? age,
  }) {
    final NameRepository repo = _nameRepos[country] ?? _nameRepos['default']!;
    final Gender gender = _randomGender(rng);
    final String firstName = _pickName(repo, gender, rng);
    final String lastName = rng.pickRandom(repo.lastNames);
    final String fullName = '$firstName $lastName';
    final NpcRole role = NpcRole.forRelationshipType(relationshipTypeId);
    final int typicalAge = generateAge(
      rng,
      relationshipTypeId,
      playerAge ?? 20,
    );
    final List<TraitType> visibleTraits = _pickTraits(rng, 1, 2);
    final List<TraitType> hiddenTraits = _pickTraits(
      rng,
      1,
      3,
      exclude: visibleTraits,
    );
    final double compatibility = 0.2 + rng.nextDouble() * 0.6;

    final Pronoun pronoun = _pronounFromGender(gender);
    return Npc(
      id: _generateId(rng),
      name: fullName,
      role: role,
      visibleTraits: visibleTraits,
      hiddenTraits: hiddenTraits,
      compatibilityFactor: double.parse(compatibility.toStringAsFixed(2)),
      relationshipTypeId: relationshipTypeId,
      age: age ?? typicalAge,
      gender: gender,
      pronoun: pronoun,
      country: country,
      isAlive: true,
    );
  }

  /// Seeded, because the social engine decides how a person reacts from their
  /// id. Takes its numbers apart, so the id changes nothing else about them.
  static String _generateId(SeededRandom rng) {
    final SeededRandom idRng = rng.derive([rng.callCount]);
    final List<int> bytes = List.generate(16, (_) => idRng.nextInt(256));
    return _uuid.v4(config: V4Options(bytes, null));
  }

  static Gender _randomGender(SeededRandom rng) {
    final int i = rng.nextInt(10);
    if (i < 4) return Gender.male;
    if (i < 8) return Gender.female;
    return Gender.other;
  }

  static Pronoun _pronounFromGender(Gender gender) {
    switch (gender) {
      case Gender.male:
        return Pronoun.he;
      case Gender.female:
        return Pronoun.she;
      case Gender.other:
        return Pronoun.they;
    }
  }

  String _pickName(NameRepository repo, Gender gender, SeededRandom rng) {
    final List<String> names;
    switch (gender) {
      case Gender.male:
        names = repo.firstNames.male;
        break;
      case Gender.female:
        names = repo.firstNames.female;
        break;
      case Gender.other:
        names = rng.nextBool() ? repo.firstNames.male : repo.firstNames.female;
        break;
    }
    return rng.pickRandom(names);
  }

  /// People the player knows from work, who are old enough to work.
  static const Set<String> workTypeIds = {'colleague', 'boss', 'work_spouse'};

  /// An age that fits what a person is to a player of [playerAge].
  static int generateAge(SeededRandom rng, String typeId, int playerAge) {
    final (int youngest, int years) = _ageOffsets(typeId);
    return max(_minAge(typeId), playerAge + youngest + rng.nextInt(years));
  }

  /// The ages [generateAge] picks from.
  static AgeRange ageRange(String typeId, int playerAge) {
    final (int youngest, int years) = _ageOffsets(typeId);
    final int minAge = _minAge(typeId);
    final int youngestAge = playerAge + youngest;
    return (
      min: max(minAge, youngestAge),
      max: max(minAge, youngestAge + years - 1),
    );
  }

  static int _minAge(String typeId) =>
      workTypeIds.contains(typeId) ? kMinWorkingAge : 0;

  /// The youngest a person can be compared with the player, and how many years
  /// there are to choose from.
  static (int, int) _ageOffsets(String typeId) => switch (typeId) {
    'mother' || 'father' => (20, 15),
    'grandparent' => (45, 15),
    'sibling' => (-4, 8),
    'child' || 'nephew_niece' => (-29, 10),
    'grandchild' => (-59, 15),
    'uncle_aunt' => (15, 20),
    'cousin' => (-5, 10),
    'classmate' => (-2, 4),
    _ when workTypeIds.contains(typeId) => (-5, 20),
    _ => (-8, 16),
  };

  List<TraitType> _pickTraits(
    SeededRandom rng,
    int minCount,
    int maxCount, {
    List<TraitType> exclude = const [],
  }) {
    final List<TraitType> available = TraitType.values
        .where((TraitType t) => !exclude.contains(t))
        .toList();
    final int count = minCount + rng.nextInt(maxCount - minCount + 1);
    final List<TraitType> picked = [];
    for (int i = 0; i < count && available.isNotEmpty; i++) {
      final int index = rng.nextInt(available.length);
      picked.add(available.removeAt(index));
    }
    return picked;
  }
}
