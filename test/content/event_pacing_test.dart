import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/asset_files.dart';
import '../helpers/life_record.dart';
import '../helpers/life_simulator.dart';
import '../helpers/life_statistics.dart';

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
    final LifeSimulator simulator = LifeSimulator(
      events: readEventContent(contentUnderTest),
    );
    final List<LifeRecord> lives = [
      for (int seed = 1; seed <= 200; seed++) simulator.play(seed),
    ];
    for (final LifeRecord life in lives) {
      expect(
        life.events.map((LivedEvent e) => e.event.id).toSet(),
        hasLength(life.events.length),
        reason: 'once per life',
      );
    }
    final double perLife = average(lives.map((l) => l.events.length));
    final List<double?> perDecade = eventsPerDecade(lives);
    final double shared = sharedEvents(lives);
    // ignore: avoid_print
    print(
      'Events per life: ${perLife.toStringAsFixed(1)}. By decade: '
      '${perDecade.map((d) => d?.toStringAsFixed(1)).toList()}. '
      'Shared by two lives: ${(shared * 100).round()}%. '
      'More: dart run tool/life_report.dart',
    );

    expect(perLife, greaterThan(10));
    // The 35 events of today are nearly all used up in a life.
    expect(shared, lessThan(0.9));
    for (int decade = 1; decade <= 6; decade++) {
      expect(perDecade[decade], greaterThan(0.8), reason: '${decade}0s');
    }
    for (final double? events in perDecade) {
      expect((events ?? 0) / perLife, lessThan(0.4));
    }
  });

  test('the same seed and choices give the same life', () {
    // Everything a life holds, every year: its log, its people, its numbers.
    List<String> record(LifeSimulator simulator, int seed) {
      final LifeRecord life = simulator.play(seed);
      return [...life.years, life.end].map(jsonEncode).toList();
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
