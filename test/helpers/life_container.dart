import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_repositories.dart';

const String kLifeId = 'life';
const String kSoulId = 'soul';

/// The app's real controllers and engines over repositories in memory.
ProviderContainer buildLifeContainer({
  FakeLifeRepository? lives,
  FakeSoulRepository? souls,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lifeRepositoryProvider.overrideWithValue(lives ?? FakeLifeRepository()),
      soulRepositoryProvider.overrideWithValue(souls ?? FakeSoulRepository()),
      achievementRepositoryProvider.overrideWithValue(
        FakeAchievementRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// A soul in the middle of [buildLife].
Soul buildSoul() => Soul(
  id: kSoulId,
  name: 'Soul',
  subjects: const [],
  createdAt: DateTime(2026),
  currentLifeId: kLifeId,
);

Life buildLife(LifeState state) => Life(
  id: kLifeId,
  soulId: kSoulId,
  seed: 1,
  templateId: 'the_scholar',
  state: state,
);
