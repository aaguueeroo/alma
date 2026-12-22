import 'package:alma/data/database/app_database.dart';
import 'package:alma/data/repositories/achievement_repository.dart';
import 'package:alma/data/repositories/soul_repository.dart';

/// Operations on everything the player has saved, across repositories.
class GameDataRepository {
  GameDataRepository({
    required this.database,
    required this.soulRepository,
    required this.achievementRepository,
  });

  final AppDatabase database;
  final SoulRepository soulRepository;
  final AchievementRepository achievementRepository;

  /// Deletes every soul and life and locks every achievement: all or nothing.
  Future<void> deleteAll() {
    return database.transaction(() async {
      await soulRepository.deleteAllSouls();
      await achievementRepository.lockAllAchievements();
    });
  }
}
