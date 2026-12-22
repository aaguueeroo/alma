import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alma/app/utils/error_logger.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/core/models/settings/text_size.dart';
import 'package:alma/data/repositories/settings_repository.dart';

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController({
    required this.settingsRepository,
    required AppSettings initialSettings,
  }) : super(initialSettings);

  final SettingsRepository settingsRepository;

  Future<void> setTextSize(TextSize textSize) =>
      _update(state.copyWith(textSize: textSize));

  Future<void> setShowDebugButton(bool showDebugButton) =>
      _update(state.copyWith(showDebugButton: showDebugButton));

  /// The change applies at once; if it can't be saved it lasts until the game
  /// is closed.
  Future<void> _update(AppSettings settings) async {
    state = settings;
    try {
      await settingsRepository.save(settings);
    } catch (e, stackTrace) {
      ErrorLogger.logError(e, stackTrace, 'SettingsController.save');
    }
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(preferences: SharedPreferencesAsync());
});

/// The settings the game starts with. `main` overrides it with the saved ones,
/// read before the first frame.
final initialSettingsProvider = Provider<AppSettings>((ref) {
  return const AppSettings();
});

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
      return SettingsController(
        settingsRepository: ref.watch(settingsRepositoryProvider),
        initialSettings: ref.watch(initialSettingsProvider),
      );
    });
