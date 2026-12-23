import 'package:flutter/material.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/ui/debug/widgets/debug_action_event_tile.dart';

/// An action with a button that performs it in the current life, and says why
/// when it could not be done.
class DebugActionTile extends StatelessWidget {
  const DebugActionTile({
    super.key,
    required this.action,
    required this.effectsSummary,
    required this.onPerform,
  });

  final GameAction action;
  final String effectsSummary;

  /// Returns whether the action ran.
  final Future<bool> Function() onPerform;

  @override
  Widget build(BuildContext context) {
    return DebugActionEventTile(
      title: action.name,
      description: action.description,
      effectsSummary: effectsSummary,
      onTrigger: () => _perform(context),
    );
  }

  Future<void> _perform(BuildContext context) async {
    final bool ran = await onPerform();
    if (ran || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'The action did not run: an event is waiting, the life has ended, '
          'or there is not enough time or health for it',
        ),
      ),
    );
  }
}
