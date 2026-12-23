import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/asset_files.dart';
import '../helpers/event_targets.dart';
import '../helpers/life_record.dart';
import '../helpers/life_simulator.dart';
import '../helpers/life_statistics.dart';
import '../helpers/parallel_lives.dart';

/// The targets of docs/features/events/life-events.md, over whole simulated
/// lives. If one fails after changing events or how the player acts, look at
/// `dart run tool/life_report.dart`, then retune the chances with
/// `dart run tool/calibrate_events.dart`, `kBaseEventChance` or
/// `MoralImpactTuning.eventImpactScale`.
void main() {
  const int count = 200;
  EventContent readEvents() => readEventContent(contentUnderTest);

  test('the lives of the shipped events meet the targets', () async {
    final List<WatchedLife> watched = await playInParallel(
      count,
      watchLife,
      readEvents: readEvents,
    );
    for (final WatchedLife w in watched) {
      expect(w.happened, hasLength(w.life.events.length), reason: 'once each');
    }
    final EventContent content = readEvents();
    final List<EventTarget> targets = checkTargets(
      watched,
      await playEveryAnswer(count, readEvents: readEvents),
      [...content.life, ...content.health],
    );
    // ignore: avoid_print
    print(targets.join('\n'));
    expect(targets.where((t) => !t.isNearlyMet), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));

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
