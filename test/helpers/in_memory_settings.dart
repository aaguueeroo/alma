import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:alma/data/repositories/settings_repository.dart';

/// A real [SettingsRepository] on a fake device storage holding [stored].
SettingsRepository inMemorySettingsRepository([
  Map<String, Object> stored = const <String, Object>{},
]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(Map<String, Object>.of(stored));
  return SettingsRepository(preferences: SharedPreferencesAsync());
}
