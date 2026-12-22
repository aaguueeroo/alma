import 'dart:convert';
import 'dart:io';

import 'package:alma/core/models/event.dart';

/// The game's content files, read from the repository.

const String kEventsFolder = 'assets/data/events';
const String kHealthEventsFile = 'assets/data/health/health_events.json';

List<Map<String, dynamic>> readJsonList(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as List<dynamic>)
        .cast<Map<String, dynamic>>();

Map<String, dynamic> readJsonMap(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<T> readModels<T>(String path, T Function(Map<String, dynamic>) fromJson) =>
    readJsonList(path).map(fromJson).toList();

List<Map<String, dynamic>> readLifeEventsJson() {
  final List<String> paths =
      Directory(kEventsFolder)
          .listSync()
          .map((FileSystemEntity f) => f.path)
          .where((String path) => path.endsWith('.json'))
          .toList()
        ..sort();
  return paths.expand(readJsonList).toList();
}

List<GameEvent> readLifeEvents() =>
    readLifeEventsJson().map(GameEvent.fromJson).toList();

List<GameEvent> readHealthEvents() =>
    readModels(kHealthEventsFile, GameEvent.fromJson);
