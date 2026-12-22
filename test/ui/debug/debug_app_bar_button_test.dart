import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import 'package:alma/ui/debug/widgets/debug_app_bar_button.dart';
import '../../helpers/in_memory_settings.dart';

void main() {
  testWidgets('is hidden until the setting is turned on', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            inMemorySettingsRepository(),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DebugAppBarButton(
              navigationContext: DebugNavigationContext.mainMenu,
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Debug'), findsNothing);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(DebugAppBarButton)),
    );
    await container
        .read(settingsControllerProvider.notifier)
        .setShowDebugButton(true);
    await tester.pump();
    expect(find.byTooltip('Debug'), findsOneWidget);
  });
}
