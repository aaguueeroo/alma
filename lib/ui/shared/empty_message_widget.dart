import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';

/// A panel that says there is nothing to show, and why.
class EmptyMessageWidget extends StatelessWidget {
  const EmptyMessageWidget({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: kPaddingAll24,
      decoration: BoxDecoration(
        color: Color.lerp(colors.surface, Colors.white, 0.06)!,
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
