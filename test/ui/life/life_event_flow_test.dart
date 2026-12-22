import 'package:alma/core/models/enums/gender.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/life/life_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';

class _FakeLifeRepository extends Fake implements LifeRepository {
  @override
  Future<void> saveLife(Life life) async {}
}

void main() {
  testWidgets('a debug-triggered event shows its person in the scene, the '
      'result and the log', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ProviderContainer container = ProviderContainer(
      overrides: [
        lifeRepositoryProvider.overrideWithValue(_FakeLifeRepository()),
      ],
    );
    addTearDown(container.dispose);
    final Life life = Life(
      id: 'life',
      soulId: 'soul',
      seed: 1,
      templateId: 'template',
      state: buildLifeState(
        people: [buildPerson('Leo', gender: Gender.male)],
      ).copyWith(lifeData: {'name': 'Player'}),
    );
    await tester.runAsync(
      () => container.read(lifeControllerProvider.notifier).loadLife(life),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LifeShellScreen(),
        ),
      ),
    );

    final DebugController debug = container.read(debugControllerProvider);
    final event = buildEvent(
      description: '{friend} calls at midnight.',
      cast: {'friend': kFriendSlot},
      outcomes: const [
        EventOutcome(weight: 0, resultDialogText: 'Never.'),
        EventOutcome(
          resultDialogText: 'You told {friend_object} no.',
          logMessage: 'You refused to lie for {friend}.',
          consequences: EventConsequences(relationshipChanges: {'friend': -10}),
        ),
      ],
    );
    expect(await debug.debugTriggerEvent(event), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Leo calls at midnight.'), findsOneWidget);

    await tester.tap(find.text('Choose.'));
    await tester.pumpAndSettle();
    expect(find.text('You told him no.'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('You refused to lie for Leo.', findRichText: true),
      findsOneWidget,
    );

    final bool happenedWithNobody = await debug.debugTriggerEvent(
      event.copyWith(cast: {'friend': kFriendSlot.copyWith(minAge: 200)}),
    );
    expect(happenedWithNobody, isFalse);
  });
}
