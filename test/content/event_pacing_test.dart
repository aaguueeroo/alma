import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/asset_files.dart';
import '../helpers/event_targets.dart';
import '../helpers/life_record.dart';
import '../helpers/life_simulator.dart';
import '../helpers/life_statistics.dart';
import '../helpers/play_style.dart';

/// The targets of docs/features/events/life-events.md, over whole simulated
/// lives. If one fails after changing events or how the player acts, look at
/// `dart run tool/life_report.dart`, then retune the chances with
/// `dart run tool/calibrate_events.dart`, `kBaseEventChance` or
/// `MoralImpactTuning.eventImpactScale`.
void main() {
  const int count = 200;
  EventContent readEvents() => readEventContent(contentUnderTest);

  test('the lives of the shipped events meet the targets', () async {
    final Map<String, WatchedStyle> watched = await watchEveryPlayer(
      count,
      readEvents: readEvents,
    );
    for (final WatchedLife w in watched.values.flattened) {
      expect(w.happened, hasLength(w.life.events.length), reason: 'once each');
    }
    final EventContent content = readEvents();
    final List<EventTarget> targets = checkTargets(
      watched,
      [...content.life, ...content.health],
      ordinary: await playEveryAnswer(count, readEvents: readEvents),
      moderate: await playEveryAnswer(
        count,
        style: kModerate,
        readEvents: readEvents,
      ),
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
