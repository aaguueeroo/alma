import 'dart:math';

import 'package:collection/collection.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';

/// Gives an age to the people a life starts with, whose template doesn't say
/// it. The same life always gets the same ages, so lives saved before people
/// had ages can get theirs when they load.
class StartingAgeAssigner {
  StartingAgeAssigner._();

  static const int _rngSalt = 3;
  static const int _minMotherAge = 16;

  static LifeState assign(LifeState state, int lifeSeed) {
    LifeState newState = state;
    // The mother first: her age limits her children's.
    final List<Relationship> people = [
      ...state.knownRelationships.where((r) => r.displayTypeId == 'mother'),
      ...state.knownRelationships.where((r) => r.displayTypeId != 'mother'),
    ];
    for (final (int index, Relationship person) in people.indexed) {
      if (person.npc.age != null) continue;
      final int metAt = person.metAt ?? kStartingAge;
      final int age = _ageFor(
        person,
        metAt,
        _motherAge(newState, metAt),
        SeededRandom(lifeSeed).derive([_rngSalt, index]),
      );
      newState = newState.withUpdatedRelationship(
        person.npc.id,
        (Relationship r) => r.copyWith(
          metAt: metAt,
          npc: r.npc.copyWith(age: age),
        ),
      );
    }
    return newState;
  }

  /// The youngest, when a parent is only known as one and counts as a mother.
  static int? _motherAge(LifeState state, int playerAge) => state
      .knownRelationships
      .where((Relationship r) => r.displayTypeId == 'mother')
      .map((Relationship r) => r.ageWhenPlayerIs(playerAge))
      .nonNulls
      .minOrNull;

  static int _ageFor(
    Relationship person,
    int playerAge,
    int? motherAge,
    SeededRandom rng,
  ) {
    int age = NpcFactory.generateAge(rng, person.displayTypeId, playerAge);
    if (person.displayTypeId != 'sibling') return age;
    if (person.npc.displayName.toLowerCase().contains('older')) {
      age = max(age, playerAge + 1);
    }
    return motherAge == null
        ? age
        : min(age, max(0, motherAge - _minMotherAge));
  }
}
