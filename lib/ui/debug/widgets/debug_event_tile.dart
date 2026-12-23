import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/providers/debug/debug_controller.dart';
import 'package:alma/providers/debug/debug_trigger_result.dart';
import 'package:alma/ui/debug/widgets/debug_action_event_tile.dart';

/// An event with what each choice can lead to, and a button that makes it
/// happen in the current life.
class DebugEventTile extends ConsumerWidget {
  const DebugEventTile({super.key, required this.event});

  final GameEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DebugActionEventTile(
      title: event.title,
      description: event.description,
      effectsSummary: event.choices.map(_choiceSummary).join('\n'),
      onTrigger: () => _trigger(context, ref),
    );
  }

  Future<void> _trigger(BuildContext context, WidgetRef ref) async {
    final DebugTriggerResult result = await ref
        .read(debugControllerProvider)
        .debugTriggerEvent(event);
    if (!context.mounted) return;
    final String? message = switch (result) {
      // The life screen shows the event by itself.
      DebugTriggerResult.triggered when _isLifeOpen(context) => null,
      DebugTriggerResult.triggered => 'The event is waiting in the life',
      DebugTriggerResult.anotherIsWaiting =>
        'An event is already waiting: open the life to answer it',
      DebugTriggerResult.impossible =>
        'The life has ended, or nobody can fill the cast: '
            '${event.cast.keys.join(', ')}',
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _isLifeOpen(BuildContext context) => GoRouter.of(context)
      .routerDelegate
      .currentConfiguration
      .matches
      .any((RouteMatchBase match) => match.matchedLocation == '/life');

  String _choiceSummary(EventOption choice) {
    final String outcomes = choice.outcomes
        .map(
          (EventOutcome o) =>
              'x${o.weight} ${_consequencesSummary(o.consequences)}',
        )
        .join(' | ');
    return '${choice.description}: $outcomes';
  }

  String _consequencesSummary(EventConsequences c) {
    return [
      'health${_signed(c.healthChange)}',
      'money${_signed(c.moneyChange)}',
      if (c.relationshipTargetId != null)
        'rel${_signed(c.relationshipChange)}',
      if (c.relationshipChanges.isNotEmpty) 'rel${c.relationshipChanges}',
      if (c.relationshipTypeChanges.isNotEmpty)
        'becomes${c.relationshipTypeChanges}',
      if (c.relationshipEnds.isNotEmpty) 'ends${c.relationshipEnds}',
      if (c.cohabitingChanges.isNotEmpty) 'cohabits${c.cohabitingChanges}',
      for (final MapEntry(:key, :value) in c.newPeople.entries)
        'new $key (${value.relationshipTypeId})',
      if (c.castDeaths.isNotEmpty) 'dies${c.castDeaths}',
      if (c.causesDeath) 'you die',
      if (c.unlockEventId != null) 'unlocks ${c.unlockEventId}',
    ].join(', ');
  }

  String _signed(int value) => value >= 0 ? '+$value' : '$value';
}
