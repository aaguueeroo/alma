import 'package:alma/core/models/life.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/event_engine.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/core/models/soul_subject.dart';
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
  double eventChance = kBaseEventChance,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lifeRepositoryProvider.overrideWithValue(lives ?? FakeLifeRepository()),
      soulRepositoryProvider.overrideWithValue(souls ?? FakeSoulRepository()),
      achievementRepositoryProvider.overrideWithValue(
        FakeAchievementRepository(),
      ),
      eventEngineProvider.overrideWith(
        (Ref ref) => EventEngine(
          probabilityEngine: ref.watch(probabilityEngineProvider),
          socialEngine: ref.watch(socialEngineProvider),
          eventChance: eventChance,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// A soul in the middle of [buildLife].
Soul buildSoul({
  bool isPassed = false,
  int remainingLives = kDefaultMaxLives,
  String? currentLifeId = kLifeId,
}) => Soul(
  id: kSoulId,
  name: 'Soul',
  subjects: [
    SoulSubject(type: SoulSubjectType.courage, isPassed: isPassed),
  ],
  remainingLives: remainingLives,
  createdAt: DateTime(2026),
  currentLifeId: currentLifeId,
);

Life buildLife(LifeState state) => Life(
  id: kLifeId,
  soulId: kSoulId,
  seed: 1,
  templateId: 'the_scholar',
  state: state,
);
