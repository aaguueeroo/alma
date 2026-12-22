import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// A line of a list, with its bullet.
class StoreBulletRowWidget extends StatelessWidget {
  const StoreBulletRowWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: kSpacing8),
          child: Icon(
            Icons.circle,
            size: kSpacing4,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        kHorizontalGap12,
        Expanded(child: Text(text)),
      ],
    );
  }
}
