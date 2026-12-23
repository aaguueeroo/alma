import 'package:alma/core/engine/starting_age_assigner.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';

Relationship _aliased(String name, String type, String alias) {
  final Relationship r = buildPerson(name, type: type);
  return r.copyWith(npc: r.npc.copyWith(alias: alias));
}

void main() {
  test('everyone a life starts with gets an age that makes sense', () {
    for (int seed = 0; seed < 300; seed++) {
      final LifeState state = StartingAgeAssigner.assign(
        buildLifeState(
          age: 0,
          people: [
            _aliased('Rafael', 'sibling', 'Older Brother'),
            _aliased('Ana', 'mother', 'Mother'),
            buildPerson('Lucas'),
          ],
        ),
        seed,
      );
      final [brother, mother, friend] = state.knownRelationships
          .map((Relationship r) => r.ageWhenPlayerIs(0)!)
          .toList();
      expect(mother, inInclusiveRange(20, 34));
      expect(brother, greaterThan(0));
      expect(mother - brother, greaterThanOrEqualTo(16));
      expect(friend, lessThan(10));
    }
  });

  test(
    'a life saved without ages gets the ones it would have started with',
    () {
      LifeState life(int age) => buildLifeState(
        age: age,
        people: [_aliased('Ana', 'mother', 'Mother'), buildPerson('Leo')],
      );
      final LifeState born = StartingAgeAssigner.assign(life(0), 7);
      final LifeState loaded = StartingAgeAssigner.assign(life(40), 7);
      expect(loaded.knownRelationships, born.knownRelationships);
      expect(
        loaded.knownRelationships.first.ageWhenPlayerIs(40),
        born.knownRelationships.first.ageWhenPlayerIs(0)! + 40,
      );
      expect(StartingAgeAssigner.assign(loaded, 99), loaded);
    },
  );
}
