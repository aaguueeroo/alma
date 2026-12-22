import 'dart:convert';

import 'package:alma/core/models/life.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/life_simulator.dart';

/// The pacing of the shipped events, over whole simulated lives. If it fails
/// after adding or removing events, retune `kBaseEventChance` with the numbers
/// this test prints.
///
/// The limits below are INTERIM: they hold today's content in place, and green
/// does not mean that the pacing meets the spec. When the full content lands
/// they become the targets of docs/features/events/life-events.md (200 lives,
/// 30 to 55 events each, at least 2 in every decade, at most 70% shared).
void main() {
  test('events are spread over a life, and lives differ', () {
    const int lives = 100;
    const int years = 80;
    final LifeSimulator simulator = LifeSimulator();
    final List<double> perDecade = List.filled(years ~/ 10, 0);
    final List<Set<String>> idsByLife = [];
    for (int seed = 1; seed <= lives; seed++) {
      final events = simulator.play(seed, years: years).events;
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
    // Everything a life holds, every year: its log, its people, its numbers.
    List<String> record(LifeSimulator simulator, int seed) {
      final List<String> years = [];
      final end = simulator
          .play(
            seed,
            years: 80,
            onYear: (LifeState state) => years.add(jsonEncode(state)),
          )
          .end;
      return years..add(jsonEncode(end));
    }

    final LifeSimulator first = LifeSimulator(eventChance: 0.3);
    final LifeSimulator second = LifeSimulator(eventChance: 0.3);
    final Set<String> ends = {};
    for (int seed = 1; seed <= 10; seed++) {
      final List<String> life = record(first, seed);
      expect(record(second, seed), life, reason: 'seed $seed');
      ends.add(life.last);
    }
    expect(ends, hasLength(10));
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
