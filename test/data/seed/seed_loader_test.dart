import 'package:alma/core/models/event.dart';
import 'package:alma/data/seed/seed_loader.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/asset_files.dart';

void main() {
  testWidgets('every event file in the folder ships with the app and loads', (
    WidgetTester tester,
  ) async {
    final List<GameEvent>? loaded = await tester.runAsync(
      () => SeedLoader().loadEvents(),
    );
    expect(loaded, isNotEmpty);
    expect(loaded, readEventContent().life);
  });
}
