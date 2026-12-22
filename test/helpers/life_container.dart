import 'package:alma/core/models/life.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Remembers the last life the game saved.
class FakeLifeRepository extends Fake implements LifeRepository {
  Life? saved;

  @override
  Future<void> saveLife(Life life) async => saved = life;
}

/// The app's real controllers and engines, saving into [repository].
ProviderContainer buildLifeContainer([FakeLifeRepository? repository]) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lifeRepositoryProvider.overrideWithValue(
        repository ?? FakeLifeRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Life buildLife(LifeState state) => Life(
  id: 'life',
  soulId: 'soul',
  seed: 1,
  templateId: 'the_scholar',
  state: state,
);
