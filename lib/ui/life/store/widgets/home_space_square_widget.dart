import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';

/// One space of the home, filled when it is used.
class HomeSpaceSquareWidget extends StatelessWidget {
  const HomeSpaceSquareWidget({super.key, required this.isUsed});

  final bool isUsed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      width: kHomeSpaceSize,
      height: kHomeSpaceSize,
      decoration: BoxDecoration(
        color: isUsed ? colors.secondary : null,
        border: isUsed ? null : Border.all(color: colors.onSurfaceVariant),
        borderRadius: BorderRadius.circular(kHomeSpaceRadius),
      ),
    );
  }
}
