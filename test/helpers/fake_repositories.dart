import 'package:alma/core/models/achievement/achievement.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/data/repositories/achievement_repository.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/data/repositories/soul_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repositories that keep everything in memory.

class FakeLifeRepository extends Fake implements LifeRepository {
  FakeLifeRepository({this.saveTime = Duration.zero});

  final Duration saveTime;
  final Map<String, Life> lives = {};

  @override
  Future<void> saveLife(Life life) async {
    if (saveTime > Duration.zero) await Future<void>.delayed(saveTime);
    lives[life.id] = life;
  }

  @override
  Future<Life?> getLifeById(String id) async => lives[id];
}

class FakeSoulRepository extends Fake implements SoulRepository {
  final Map<String, Soul> souls = {};

  @override
  Future<void> updateSoul(Soul soul) async => souls[soul.id] = soul;

  @override
  Future<Soul?> getSoulById(String id) async => souls[id];

  @override
  Future<List<Soul>> getAllSouls() async => souls.values.toList();

  @override
  Future<void> saveTogether(Future<void> Function() writes) => writes();
}

class FakeAchievementRepository extends Fake implements AchievementRepository {
  @override
  Future<void> unlockAchievement(String key) async {}

  @override
  Future<List<Achievement>> getAllAchievements() async => const [];
}
