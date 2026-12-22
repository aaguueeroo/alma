import 'package:flutter_test/flutter_test.dart';

import '../helpers/life_simulator.dart';

/// The pacing of the shipped events, over whole simulated lives. If it fails
/// after adding or removing events, retune `kBaseEventChance` with the numbers
/// this test prints.
void main() {
  test('events are spread over a life, and lives differ', () {
    const int lives = 100;
    const int years = 80;
    final LifeSimulator simulator = LifeSimulator();
    final List<double> perDecade = List.filled(years ~/ 10, 0);
    final List<Set<String>> idsByLife = [];
    for (int seed = 1; seed <= lives; seed++) {
      final events = simulator.play(seed, years: years);
      for (final event in events) {
        perDecade[event.age ~/ 10] += 1 / lives;
      }
      idsByLife.add(events.map((e) => e.eventId).toSet());
      expect(idsByLife.last, hasLength(events.length), reason: 'once per life');
    }
    final double perLife = perDecade.reduce((a, b) => a + b);
    final double shared = _averageShared(idsByLife);
    // ignore: avoid_print
    print(
      'Events per life: ${perLife.toStringAsFixed(1)}. By decade: '
      '${perDecade.map((d) => d.toStringAsFixed(1)).toList()}. '
      'Shared by two lives: ${(shared * 100).round()}%.',
    );

    expect(perLife, greaterThan(10));
    expect(shared, lessThan(0.75));
    for (int decade = 1; decade <= 6; decade++) {
      expect(perDecade[decade], greaterThan(0.8), reason: '${decade}0s');
    }
    for (final double events in perDecade) {
      expect(events / perLife, lessThan(0.4));
    }
  });

  test('the same seed and choices give the same life', () {
    final LifeSimulator simulator = LifeSimulator();
    expect(simulator.play(7, years: 80), simulator.play(7, years: 80));
  });
}

/// How much of the shorter life's events the other life also had.
double _averageShared(List<Set<String>> lives) {
  double total = 0;
  int pairs = 0;
  for (int i = 0; i < lives.length; i++) {
    for (int j = i + 1; j < lives.length; j++) {
      final int shorter = lives[i].length < lives[j].length
          ? lives[i].length
          : lives[j].length;
      if (shorter == 0) continue;
      total += lives[i].intersection(lives[j]).length / shorter;
      pairs++;
    }
  }
  return total / pairs;
}
