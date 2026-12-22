import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/app/theme/app_theme.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/core/models/settings/text_size.dart';
import 'package:alma/core/models/soul.dart';
import 'package:alma/core/models/soul_subject.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/data/repositories/soul_repository.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/shared/app_text_scale.dart';
import 'package:alma/ui/soul/soul_home_screen.dart';
import '../../helpers/in_memory_settings.dart';

class _FakeSoulRepository extends Fake implements SoulRepository {
  @override
  Future<Soul?> getSoulById(String id) async => Soul(
    id: id,
    name: 'Ana',
    subjects: <SoulSubject>[
      for (final SoulSubjectType type in SoulSubjectType.values)
        SoulSubject(type: type),
    ],
    createdAt: DateTime(2026),
  );
}

class _FakeLifeRepository extends Fake implements LifeRepository {}

void main() {
  testWidgets('every subject fits with Large text on a small phone', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ProviderContainer container = ProviderContainer(
      overrides: [
        soulRepositoryProvider.overrideWithValue(_FakeSoulRepository()),
        lifeRepositoryProvider.overrideWithValue(_FakeLifeRepository()),
        settingsRepositoryProvider.overrideWithValue(
          inMemorySettingsRepository(),
        ),
        initialSettingsProvider.overrideWithValue(
          const AppSettings(textSize: TextSize.large),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(soulControllerProvider.notifier).selectSoul('soul-1');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.obsidianIvory,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (BuildContext context, Widget? child) =>
              AppTextScale(child: child!),
          home: const SoulHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Not Passed'), findsNWidgets(6));
  });
}
