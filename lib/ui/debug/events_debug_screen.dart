import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/ui/debug/widgets/debug_event_tile.dart';
import 'package:alma/ui/shared/back_button_leading.dart';

/// Every event of the game, each with a button that makes it happen.
class EventsDebugScreen extends ConsumerStatefulWidget {
  const EventsDebugScreen({super.key});

  @override
  ConsumerState<EventsDebugScreen> createState() => _EventsDebugScreenState();
}

class _EventsDebugScreenState extends ConsumerState<EventsDebugScreen> {
  late final Future<List<GameEvent>> _events = ref
      .read(debugControllerProvider)
      .getAllEvents();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButtonLeading(),
        title: const Text('Events Debug'),
      ),
      body: FutureBuilder<List<GameEvent>>(
        future: _events,
        builder: (_, AsyncSnapshot<List<GameEvent>> snapshot) {
          final List<GameEvent>? events = snapshot.data;
          if (events == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: kPaddingAll16,
            itemCount: events.length,
            itemBuilder: (_, int index) => DebugEventTile(event: events[index]),
          );
        },
      ),
    );
  }
}
