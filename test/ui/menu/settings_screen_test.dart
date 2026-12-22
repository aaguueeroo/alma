import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:alma/app/theme/app_theme.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/data/repositories/game_data_repository.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_data_controller.dart';
import 'package:alma/providers/settings/app_version_provider.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import 'package:alma/ui/menu/settings_screen.dart';
import 'package:alma/ui/shared/app_text_scale.dart';
import '../../helpers/in_memory_settings.dart';

class _FakeGameDataRepository extends Fake implements GameDataRepository {
  _FakeGameDataRepository({this.fails = false});

  final bool fails;
  int deletions = 0;

  @override
  Future<void> deleteAll() async {
    if (fails) throw StateError('disk full');
    deletions++;
  }
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  SettingsScreen screen = const SettingsScreen(),
  _FakeGameDataRepository? gameData,
  Size size = const Size(393, 852),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          inMemorySettingsRepository(),
        ),
        gameDataRepositoryProvider.overrideWithValue(
          gameData ?? _FakeGameDataRepository(),
        ),
        appVersionProvider.overrideWithValue(
          AsyncData<PackageInfo>(
            PackageInfo(
              appName: 'Alma',
              packageName: 'alma',
              version: '1.0.0',
              buildNumber: '1',
            ),
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.obsidianIvory,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) =>
            AppTextScale(child: child!),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppSettings _settings(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(SettingsScreen)),
).read(settingsControllerProvider);

void main() {
  testWidgets('shows the five items in order', (WidgetTester tester) async {
    await _pumpSettings(tester);
    final List<double> tops = <String>[
      'Text size',
      'Haptics',
      'Debug button',
      'Delete all data',
      'Version 1.0.0 (1)',
    ].map((String text) => tester.getTopLeft(find.text(text)).dy).toList();
    expect(tops, List<double>.of(tops)..sort());
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('choosing Large grows the text at once and nothing overflows '
      'on a small phone', (WidgetTester tester) async {
    await _pumpSettings(tester, size: const Size(320, 568));
    final double before = tester.getSize(find.text('Haptics')).height;

    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.text('Haptics')).height, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the whole debug row toggles the setting', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Debug button'));
    await tester.pumpAndSettle();
    expect(_settings(tester).showDebugButton, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.byTooltip('Debug'), findsNothing);
  });

  testWidgets('cannot delete data from inside a life', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(
      tester,
      screen: const SettingsScreen(canDeleteData: false),
    );
    expect(find.text('Debug button'), findsOneWidget);
    expect(find.text('Data'), findsNothing);
    expect(find.text('Delete all data'), findsNothing);
  });

  testWidgets('deletes only after confirming, and says so', (
    WidgetTester tester,
  ) async {
    final _FakeGameDataRepository gameData = _FakeGameDataRepository();
    await _pumpSettings(tester, gameData: gameData);

    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(gameData.deletions, 0);
    expect(find.text('All data deleted.'), findsNothing);

    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(gameData.deletions, 1);
    expect(find.text('All data deleted.'), findsOneWidget);
  });

  testWidgets('says when the data could not be deleted', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(tester, gameData: _FakeGameDataRepository(fails: true));
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text('The data could not be deleted. Try again.'),
      findsOneWidget,
    );
  });
}
