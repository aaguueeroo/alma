import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/app.dart';
import 'package:alma/providers/settings/settings_controller.dart';
import 'helpers/in_memory_settings.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            inMemorySettingsRepository(),
          ),
        ],
        child: const AlmaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Alma'), findsOneWidget);
  });
}
