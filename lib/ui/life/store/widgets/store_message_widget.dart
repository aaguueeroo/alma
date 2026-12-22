import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// What was just bought or let go. It is read aloud when it appears.
class StoreMessageWidget extends StatelessWidget {
  const StoreMessageWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: theme.colorScheme.inverseSurface,
        padding: kPaddingAll16,
        child: SafeArea(
          top: false,
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onInverseSurface,
            ),
          ),
        ),
      ),
    );
  }
}
