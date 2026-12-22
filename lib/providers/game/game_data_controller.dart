import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/utils/error_logger.dart';
import 'package:alma/data/repositories/game_data_repository.dart';
import 'package:alma/providers/achievement/achievement_controller.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/providers/soul/soul_controller.dart';

/// Deletes the saved game and everything the app keeps of it in memory.
class GameDataController {
  GameDataController({
    required this.gameDataRepository,
    required this.onDataDeleted,
  });

  final GameDataRepository gameDataRepository;
  final void Function() onDataDeleted;

  /// Returns whether the data was deleted. On failure nothing changes.
  Future<bool> deleteAllData() async {
    try {
      await gameDataRepository.deleteAll();
    } catch (e, stackTrace) {
      ErrorLogger.logError(e, stackTrace, 'deleteAllData');
      return false;
    }
    onDataDeleted();
    return true;
  }
}

final gameDataRepositoryProvider = Provider<GameDataRepository>((ref) {
  return GameDataRepository(
    database: ref.watch(databaseProvider),
    soulRepository: ref.watch(soulRepositoryProvider),
    achievementRepository: ref.watch(achievementRepositoryProvider),
  );
});

final gameDataControllerProvider = Provider<GameDataController>((ref) {
  return GameDataController(
    gameDataRepository: ref.watch(gameDataRepositoryProvider),
    onDataDeleted: () {
      ref.invalidate(soulControllerProvider);
      ref.invalidate(lifeControllerProvider);
      ref.invalidate(achievementControllerProvider);
    },
  );
});
