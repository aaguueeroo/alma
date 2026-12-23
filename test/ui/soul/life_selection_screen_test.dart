import 'dart:async';

import 'package:alma/app/router.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/life/life_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/life_container.dart';

void main() {
  testWidgets('a life that takes long to create opens, and only one is made', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final FakeLifeRepository lives = FakeLifeRepository(
      saveTime: const Duration(seconds: 1),
    );
    final ProviderContainer container = buildLifeContainer(lives: lives);
    await container
        .read(soulRepositoryProvider)
        .updateSoul(buildSoul(currentLifeId: null));
    // Reads the content files once, outside the test's clock.
    await tester.runAsync(() async {
      await container.read(soulControllerProvider.notifier).selectSoul(kSoulId);
      await container.read(soulControllerProvider.notifier).loadSouls();
      await container
          .read(lifeControllerProvider.notifier)
          .loadLife(buildLife(buildLifeState()));
    });
    container.read(lifeControllerProvider.notifier).clearLife();
    lives.lives.clear();
    final GoRouter router = GoRouter(routes: appRouter.configuration.routes);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/soul/choose-life'));
    await tester.pumpAndSettle();

    final Finder template = find.text('The Scholar');
    await tester.tap(template);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(template);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AlertDialog), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(LifeShellScreen), findsOneWidget);
    expect(lives.lives, hasLength(1));
  });
}
