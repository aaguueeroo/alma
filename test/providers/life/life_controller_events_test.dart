import 'dart:convert';

import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/life_container.dart';

const String _ana = 'npc_Ana';

LifeState _stateOf(ProviderContainer container) =>
    container.read(lifeControllerProvider).currentLife!.state;

Future<LifeController> _open(ProviderContainer container, Life life) async {
  final LifeController controller = container.read(
    lifeControllerProvider.notifier,
  );
  await controller.loadLife(life);
  return controller;
}

Life _lifeWithAna() => buildLife(
  buildLifeState(age: 30, people: [buildPerson('Ana', type: 'fiance')]),
);

/// An event with Ana, already resolved.
Future<void> _live(
  ProviderContainer container,
  EventConsequences consequences,
) async {
  await container
      .read(debugControllerProvider)
      .debugTriggerEvent(
        buildEvent(
          cast: {'x': kFriendSlot.copyWith(relationshipTypeIds: ['fiance'])},
          consequences: consequences,
        ),
      );
  await container.read(lifeControllerProvider.notifier).resolveEvent(0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('someone who becomes something else still has four actions a year', () async {
    final FakeLifeRepository repository = FakeLifeRepository();
    final ProviderContainer container = buildLifeContainer(repository);
    final LifeController controller = await _open(container, _lifeWithAna());
    final List<GameAction> asFiancee = controller.getNpcActions(_ana);
    expect(asFiancee, hasLength(4));
    await controller.performSocialAction(asFiancee.first, [_ana]);
    if (controller.hasPendingEvent) await controller.resolveEvent(0);

    await _live(
      container,
      const EventConsequences(relationshipTypeChanges: {'x': 'spouse'}),
    );
    List<String> ids(LifeController c) =>
        c.getNpcActions(_ana).map((GameAction a) => a.id).toList();
    final List<String> asSpouse = ids(controller);
    expect(asSpouse, hasLength(3));
    expect(asSpouse, isNot(contains(asFiancee.first.id)));

    final Life saved = repository.saved!;
    final LifeController reopened = await _open(
      buildLifeContainer(),
      saved.copyWith(
        state: LifeState.fromJson(
          jsonDecode(jsonEncode(saved.state)) as Map<String, dynamic>,
        ),
      ),
    );
    expect(ids(reopened), asSpouse);

    await controller.performSocialAction(controller.getNpcActions(_ana).first, [
      _ana,
    ]);
    expect(ids(controller), asSpouse.skip(1));
  });

  for (final (String how, EventConsequences consequences) in [
    ('died', const EventConsequences(castDeaths: ['x'])),
    ('left', const EventConsequences(relationshipEnds: ['x'])),
  ]) {
    test('nothing can be done with someone who $how', () async {
      final ProviderContainer container = buildLifeContainer();
      final LifeController controller = await _open(container, _lifeWithAna());
      final GameAction action = controller.getNpcActions(_ana).first;
      await _live(container, consequences);

      expect(controller.getNpcActions(_ana), isEmpty);
      final LifeState before = _stateOf(container);
      expect(await controller.performSocialAction(action, [_ana]), isNull);
      expect(_stateOf(container), before);

      final (LifeState after, _) = controller.socialEngine.performSocialAction(
        before,
        action,
        [_ana],
        SeededRandom(1),
        seed: 1,
      );
      expect(after.knownRelationships, before.knownRelationships);
      expect(after.logs, before.logs);

      await controller.progressYear();
      final Relationship ana = _stateOf(container).knownRelationships
          .firstWhere((Relationship r) => r.npc.id == _ana);
      expect(ana.actionIdsThisYear, isEmpty);
    });
  }

  test('nothing else happens while an event waits', () async {
    final ProviderContainer container = buildLifeContainer();
    final LifeController controller = await _open(container, _lifeWithAna());
    final GameAction action = controller.getNpcActions(_ana).first;
    await container
        .read(debugControllerProvider)
        .debugTriggerEvent(buildEvent());
    final LifeState waiting = _stateOf(container);
    await controller.progressYear();
    await controller.performAction(action);
    await controller.performSocialAction(action, [_ana]);
    expect(_stateOf(container), waiting);

    await controller.resolveEvent(0);
    await controller.progressYear();
    expect(_stateOf(container).age, waiting.age + 1);
  });
}
