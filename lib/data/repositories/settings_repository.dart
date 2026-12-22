import 'package:shared_preferences/shared_preferences.dart';
import 'package:alma/app/utils/error_logger.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/core/models/settings/text_size.dart';

/// Keeps [AppSettings] outside the game database, so they survive deleting
/// all data.
class SettingsRepository {
  SettingsRepository({required this.preferences});

  final SharedPreferencesAsync preferences;

  static const String _textSizeKey = 'settings.textSize';
  static const String _showDebugButtonKey = 'settings.showDebugButton';

  /// Never throws: a setting that can't be read takes its default, without
  /// affecting the others.
  Future<AppSettings> load() async {
    final String? textSizeName = await _read(
      _textSizeKey,
      preferences.getString,
    );
    final bool? showDebugButton = await _read(
      _showDebugButtonKey,
      preferences.getBool,
    );
    return const AppSettings().copyWith(
      textSize: TextSize.values.asNameMap()[textSizeName],
      showDebugButton: showDebugButton,
    );
  }

  Future<void> save(AppSettings settings) async {
    await preferences.setString(_textSizeKey, settings.textSize.name);
    await preferences.setBool(_showDebugButtonKey, settings.showDebugButton);
  }

  Future<T?> _read<T>(String key, Future<T?> Function(String key) read) async {
    try {
      return await read(key);
    } catch (e, stackTrace) {
      ErrorLogger.logError(e, stackTrace, 'SettingsRepository.load: $key');
      return null;
    }
  }
}
