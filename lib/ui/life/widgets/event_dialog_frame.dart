import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';

/// The box of the event dialogs. It scrolls, so a long text or a large system
/// font never pushes a button off the screen.
class EventDialogFrame extends StatelessWidget {
  const EventDialogFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: kPaddingAll16,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
        child: SingleChildScrollView(
          padding: kPaddingAll24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}
