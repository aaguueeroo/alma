import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/widgets/event_dialog_frame.dart';

class EventResultDialog extends StatelessWidget {
  const EventResultDialog({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return EventDialogFrame(
      children: [
        Text(
          l10n.eventResultDialogTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        kVerticalGap12,
        Text(message, style: Theme.of(context).textTheme.bodyLarge),
        kVerticalGap24,
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ),
      ],
    );
  }
}
