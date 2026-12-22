import 'package:flutter_test/flutter_test.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/core/models/settings/text_size.dart';
import 'package:alma/data/repositories/settings_repository.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import '../../helpers/in_memory_settings.dart';

void main() {
  test('starts with the defaults on first launch', () async {
    expect(await inMemorySettingsRepository().load(), const AppSettings());
  });

  test('a changed setting is still there after restarting', () async {
    final SettingsRepository repository = inMemorySettingsRepository();
    final SettingsController controller = SettingsController(
      settingsRepository: repository,
      initialSettings: await repository.load(),
    );
    await controller.setTextSize(TextSize.large);
    await controller.setShowDebugButton(true);

    expect(
      await repository.load(),
      const AppSettings(textSize: TextSize.large, showDebugButton: true),
    );
  });

  // The keys and values below are what released versions have stored.
  test('reads what a previous version stored', () async {
    final SettingsRepository repository = inMemorySettingsRepository({
      'settings.textSize': 'small',
      'settings.showDebugButton': true,
    });
    expect(
      await repository.load(),
      const AppSettings(textSize: TextSize.small, showDebugButton: true),
    );
  });

  test('a bad stored value takes its default and keeps the others', () async {
    final SettingsRepository unknownName = inMemorySettingsRepository({
      'settings.textSize': 'gigantic',
      'settings.showDebugButton': true,
    });
    expect(await unknownName.load(), const AppSettings(showDebugButton: true));

    final SettingsRepository wrongType = inMemorySettingsRepository({
      'settings.textSize': 3,
      'settings.showDebugButton': true,
    });
    expect(await wrongType.load(), const AppSettings(showDebugButton: true));
  });
}
