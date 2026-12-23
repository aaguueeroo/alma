import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/data/database/app_database.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/data/repositories/soul_repository.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/life_container.dart';

/// Can break when it saves the soul, as when the game closes at that moment.
class _BreakableSoulRepository extends SoulRepository {
  _BreakableSoulRepository({required super.database});

  bool isBroken = false;

  @override
  Future<void> updateSoul(Soul soul) =>
      isBroken ? throw StateError('closed') : super.updateSoul(soul);
}

void main() {
  late AppDatabase database;
  late _BreakableSoulRepository souls;
  late LifeRepository lives;
  late SoulController controller;
  late String soulId;
  final Life ended = buildLife(buildLifeState(age: 70).copyWith(isDead: true));

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    souls = _BreakableSoulRepository(database: database);
    lives = LifeRepository(database: database);
    final Soul soul = await souls.createSoul('Soul');
    soulId = soul.id;
    await souls.updateSoul(soul.copyWith(currentLifeId: kLifeId));
    await lives.saveLife(ended);
    final ProviderContainer container = ProviderContainer(
      overrides: [
        soulRepositoryProvider.overrideWithValue(souls),
        lifeRepositoryProvider.overrideWithValue(lives),
      ],
    );
    addTearDown(container.dispose);
    controller = container.read(soulControllerProvider.notifier);
    await controller.selectSoul(soulId);
  });
  tearDown(() => database.close());

  Future<void> expectCountedOnce() async {
    final Soul soul = (await souls.getSoulById(soulId))!;
    expect(soul.remainingLives, kDefaultMaxLives - 1);
    expect(soul.metaStats, {'totalLivesLived': 1, 'totalYearsLived': 70});
    expect(soul.currentLifeId, isNull);
    expect(controller.currentSoul, soul);
  }

  test('a life and its soul are saved together or not at all', () async {
    souls.isBroken = true;
    await expectLater(controller.completeLife(ended), throwsStateError);
    expect((await lives.getLifeById(kLifeId))!.isComplete, isFalse);

    // The game opens again.
    souls.isBroken = false;
    await controller.selectSoul(soulId);
    expect(await controller.completeLife(ended), isNotNull);
    expect((await lives.getLifeById(kLifeId))!.isComplete, isTrue);
    await expectCountedOnce();
  });

  test('a complete life its soul never counted counts once', () async {
    final LifeSummary summary = controller.soulEvaluator.generateLifeSummary(
      ended.state,
    );
    await lives.saveLife(ended.copyWith(isComplete: true, summary: summary));
    await controller.clearCurrentLifeIfStale(kLifeId);
    await controller.clearCurrentLifeIfStale(kLifeId);
    await expectCountedOnce();
  });

  test('a life that no longer exists costs nothing', () async {
    await database.deleteLifesBySoulId(kSoulId);
    await controller.clearCurrentLifeIfStale(kLifeId);
    final Soul soul = (await souls.getSoulById(soulId))!;
    expect(soul.currentLifeId, isNull);
    expect(soul.remainingLives, kDefaultMaxLives);
  });
}
