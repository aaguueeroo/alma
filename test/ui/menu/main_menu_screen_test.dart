import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/data/repositories/soul_repository.dart';
import 'package:alma/data/seed/seed_loader.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/menu/main_menu_screen.dart';
import '../../helpers/in_memory_settings.dart';

class _FakeSoulRepository extends Fake implements SoulRepository {
  _FakeSoulRepository(this.souls);

  final List<Soul> souls;

  @override
  Future<List<Soul>> getAllSouls() async => List<Soul>.of(souls);

  @override
  Future<void> deleteSoul(String id) async =>
      souls.removeWhere((Soul s) => s.id == id);
}

class _FakeLifeRepository extends Fake implements LifeRepository {}

class _FakeSeedLoader extends Fake implements SeedLoader {
  @override
  Future<List<LifeTemplate>> loadLifeTemplates() async => <LifeTemplate>[];
}

Future<void> _pumpMenu(WidgetTester tester, List<Soul> souls) async {
  await tester.binding.setSurfaceSize(const Size(393, 852));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soulRepositoryProvider.overrideWithValue(_FakeSoulRepository(souls)),
        lifeRepositoryProvider.overrideWithValue(_FakeLifeRepository()),
        seedLoaderProvider.overrideWithValue(_FakeSeedLoader()),
        settingsRepositoryProvider.overrideWithValue(
          inMemorySettingsRepository(),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MainMenuScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final Soul soul = Soul(
    id: 'soul-1',
    name: 'Test',
    subjects: const [],
    createdAt: DateTime(2026),
  );

  testWidgets('hides Continue Soul when there are no saved souls', (
    WidgetTester tester,
  ) async {
    await _pumpMenu(tester, <Soul>[]);
    expect(find.text('Continue Soul'), findsNothing);
    expect(find.text('Create New Soul'), findsOneWidget);
  });

  testWidgets('shows Continue Soul until the last saved soul is deleted', (
    WidgetTester tester,
  ) async {
    await _pumpMenu(tester, <Soul>[soul]);
    expect(find.text('Continue Soul'), findsOneWidget);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(MainMenuScreen)),
    );
    await container.read(soulControllerProvider.notifier).deleteSoul(soul.id);
    await tester.pumpAndSettle();
    expect(find.text('Continue Soul'), findsNothing);
  });
}
