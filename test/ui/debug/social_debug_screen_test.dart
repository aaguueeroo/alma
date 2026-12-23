import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/debug/social_debug_screen.dart';
import 'package:alma/ui/debug/widgets/debug_action_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/life_container.dart';

void main() {
  testWidgets('an action goes to someone who is still in the life', (
    WidgetTester tester,
  ) async {
    final Relationship leo = buildPerson('Leo');
    final Relationship dead = leo.copyWith(
      isActive: false,
      npc: leo.npc.copyWith(isAlive: false),
    );
    final ProviderContainer container = buildLifeContainer();
    await tester.runAsync(
      () => container
          .read(lifeControllerProvider.notifier)
          .loadLife(
            buildLife(buildLifeState(people: [dead, buildPerson('Ana')])),
          ),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SocialDebugScreen()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final Finder trigger = find.descendant(
      of: find.byType(DebugActionTile).first,
      matching: find.text('Trigger'),
    );
    await tester.scrollUntilVisible(
      trigger,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    Relationship personCalled(String name) => container
        .read(lifeControllerProvider)
        .currentLife!
        .state
        .knownRelationships
        .firstWhere((Relationship r) => r.npc.name == name);
    expect(personCalled('Leo').usedActionIds, isEmpty);
    expect(personCalled('Ana').usedActionIds, hasLength(1));
  });
}
