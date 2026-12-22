import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/achievement/achievement.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/data/database/app_database.dart';
import 'package:alma/data/repositories/achievement_repository.dart';
import 'package:alma/providers/game/game_data_controller.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/soul/soul_controller.dart';

class _FailingAchievementRepository extends AchievementRepository {
  _FailingAchievementRepository({required super.database});

  @override
  Future<void> lockAllAchievements() async => throw StateError('disk full');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    await AchievementRepository(database: database).seedAchievements([
      const Achievement(id: 'a', key: 'first_life', name: 'A', description: ''),
    ]);
    await AchievementRepository(
      database: database,
    ).unlockAchievement('first_life');
  });

  Future<Soul> createPlayedSoul(ProviderContainer container) async {
    await container.read(soulControllerProvider.notifier).createSoul('Ana');
    final Soul soul = container.read(soulControllerProvider).currentSoul!;
    await database.insertLife(
      LivesTableCompanion(
        id: const Value('life-1'),
        soulId: Value(soul.id),
        seed: const Value(1),
        templateId: const Value('t'),
        stateJson: const Value('{}'),
      ),
    );
    return soul;
  }

  test('deletes souls and lives, and locks achievements', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    final Soul soul = await createPlayedSoul(container);

    expect(
      await container.read(gameDataControllerProvider).deleteAllData(),
      isTrue,
    );

    expect(await database.getAllSouls(), isEmpty);
    expect(await database.getLivesBySoulId(soul.id), isEmpty);
    expect((await database.getAllAchievements()).single.unlockedAt, isNull);
    final SoulState soulState = container.read(soulControllerProvider);
    expect(soulState.souls, isEmpty);
    expect(soulState.currentSoul, isNull);
  });

  test('a failure half way leaves everything as it was', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        achievementRepositoryProvider.overrideWithValue(
          _FailingAchievementRepository(database: database),
        ),
      ],
    );
    addTearDown(container.dispose);
    final Soul soul = await createPlayedSoul(container);

    expect(
      await container.read(gameDataControllerProvider).deleteAllData(),
      isFalse,
    );

    expect(await database.getAllSouls(), hasLength(1));
    expect(await database.getLivesBySoulId(soul.id), hasLength(1));
    expect((await database.getAllAchievements()).single.unlockedAt, isNotNull);
    expect(container.read(soulControllerProvider).souls, hasLength(1));
  });
}
