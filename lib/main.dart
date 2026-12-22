import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alma/app/app.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/data/repositories/settings_repository.dart';
import 'package:alma/providers/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SettingsRepository settingsRepository = SettingsRepository(
    preferences: SharedPreferencesAsync(),
  );
  final AppSettings settings = await settingsRepository.load();
  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const AlmaApp(),
    ),
  );
}
