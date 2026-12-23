import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';

import 'asset_files.dart';
import 'life_simulator.dart';

/// Plays the seeds 1 to [count] shared out among the processors, each worker
/// with its own game, and returns what [play] made of each life, by seed.
///
/// [play] runs in another isolate: it can only use what can be sent there.
Future<List<T>> playInParallel<T>(
  int count,
  T Function(LifeSimulator game, int seed) play, {
  EventContent Function() readEvents = readEventContent,
  double eventChance = kBaseEventChance,
}) async {
  final int workers = min(count, max(1, Platform.numberOfProcessors - 2));
  final List<List<T>> parts = await Future.wait([
    for (int worker = 0; worker < workers; worker++)
      Isolate.run(() {
        final LifeSimulator game = LifeSimulator(
          eventChance: eventChance,
          events: readEvents(),
        );
        return [
          for (int seed = worker + 1; seed <= count; seed += workers)
            play(game, seed),
        ];
      }),
  ]);
  return [for (int i = 0; i < count; i++) parts[i % workers][i ~/ workers]];
}
