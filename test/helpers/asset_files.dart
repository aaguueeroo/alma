import 'dart:convert';
import 'dart:io';

import 'package:alma/core/models/event.dart';

/// The game's content files, read from the repository.

List<Map<String, dynamic>> readJsonList(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as List<dynamic>)
        .cast<Map<String, dynamic>>();

Map<String, dynamic> readJsonMap(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<T> readModels<T>(String path, T Function(Map<String, dynamic>) fromJson) =>
    readJsonList(path).map(fromJson).toList();

/// The events of the game, or of a folder laid out like `assets/data`.
typedef EventContent = ({List<GameEvent> life, List<GameEvent> health});

const EventContent kNoEvents = (life: [], health: []);

const String kGameContent = 'assets/data';

/// The events the content, pacing and balance tests look at: the game's, or the
/// ones being prepared somewhere else, with the environment variable
/// `ALMA_CONTENT` set to their folder.
final String contentUnderTest =
    Platform.environment['ALMA_CONTENT'] ?? kGameContent;

/// The event files under [content]: every file of its `events` folder.
List<String> lifeEventFiles([String content = kGameContent]) =>
    Directory('$content/events')
        .listSync()
        .map((FileSystemEntity f) => f.path)
        .where((String path) => path.endsWith('.json'))
        .toList()
      ..sort();

String healthEventsFile([String content = kGameContent]) =>
    '$content/health/health_events.json';

EventContent readEventContent([String content = kGameContent]) => (
  life: lifeEventFiles(content)
      .expand((String path) => readModels(path, GameEvent.fromJson))
      .toList(),
  health: readModels(healthEventsFile(content), GameEvent.fromJson),
);
