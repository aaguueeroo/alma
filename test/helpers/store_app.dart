import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/app/router.dart';
import 'package:alma/app/theme/app_theme.dart';
import 'package:alma/app/theme/theme_data.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/data/repositories/life_repository.dart';
import 'package:alma/data/seed/seed_loader.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';

import 'store_fixtures.dart';

class FakeLifeRepository extends Fake implements LifeRepository {
  Life? saved;

  @override
  Future<void> saveLife(Life life) async => saved = life;
}

const TextStyle _style = TextStyle(fontSize: 14, height: 1.4);

/// The app's theme with the colors that matter here and no downloaded fonts.
ThemeData _testTheme() => AppTheme.buildFrom(
  AppThemeData(
    colorScheme: const ColorScheme.dark(),
    uiTextTheme: Typography.material2021().white,
    narrativeTextTheme: Typography.material2021().white,
    radiusSmall: 8,
    radiusDefault: 12,
    radiusLarge: 16,
    screenPaddingHorizontal: 28,
    screenPaddingVertical: 28,
    sectionGap: 28,
    listItemSpacing: 18,
    fadeDuration: Duration.zero,
    cardElevation: 0,
    buttonHeight: 48,
    extension: const AppThemeExtension(
      narrativeDisplayLarge: _style,
      narrativeHeadlineLarge: _style,
      narrativeHeadlineMedium: _style,
      narrativeTitleLarge: _style,
      narrativeTitleMedium: _style,
      narrativeBodyLarge: _style,
      narrativeBodyMedium: _style,
      accentColor: Colors.white,
      mutedColor: Colors.white,
      screenPadding: EdgeInsets.zero,
      sectionGap: 28,
      radiusDefault: 12,
      radiusSmall: 8,
    ),
  ),
);

/// The real assets, except for the store's items.
class _TestSeedLoader extends SeedLoader {
  @override
  Future<List<StoreItem>> loadStoreItems() async => testItems;
}

/// Opens the store of a life, or another [location], in the real app, with the fixtures' catalogue.
Future<FakeLifeRepository> pumpStore(
  WidgetTester tester,
  LifeState state, {
  Size size = const Size(393, 852),
  double textScale = 1,
  String location = '/life/store',
  String templateId = 'the_scholar',
  ThemeData? theme,
  SeedLoader? seedLoader,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final FakeLifeRepository repository = FakeLifeRepository();
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lifeRepositoryProvider.overrideWithValue(repository),
      seedLoaderProvider.overrideWithValue(seedLoader ?? _TestSeedLoader()),
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(
    () => container
        .read(lifeControllerProvider.notifier)
        .loadLife(
          Life(
            id: 'life',
            soulId: 'soul',
            seed: 1,
            templateId: templateId,
            state: state,
          ),
        ),
  );
  appRouter.go(location);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: theme ?? _testTheme(),
        routerConfig: appRouter,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}
