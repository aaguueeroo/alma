import 'package:flutter/material.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';

/// The icon and text that say why an item can't be bought, or that it's yours.
class StoreStatusLineWidget extends StatelessWidget {
  const StoreStatusLineWidget({
    super.key,
    required this.reason,
    required this.text,
    required this.color,
    required this.style,
    this.iconLabel,
  });

  final StoreBlockReason reason;
  final String text;

  /// The color of a reason. What is already yours is always in gold.
  final Color color;
  final TextStyle? style;

  /// What the screen reader says before the text.
  final String? iconLabel;

  @override
  Widget build(BuildContext context) {
    final Color shownColor = reason.isAlreadyYours
        ? Theme.of(context).colorScheme.secondary
        : color;
    final double lineHeight =
        MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 0) *
        (style?.height ?? 1);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            // Keeps the icon next to the first line at any text size.
            height: lineHeight > kIconSizeSmall ? lineHeight : null,
            child: Icon(
              _icon,
              size: kIconSizeSmall,
              color: shownColor,
              semanticLabel: iconLabel,
            ),
          ),
          kHorizontalGap8,
          Expanded(
            child: Text(text, style: style?.copyWith(color: shownColor)),
          ),
        ],
      ),
    );
  }

  IconData get _icon {
    if (reason.isAlreadyYours) return Icons.check_circle_outline;
    if (reason.isAboutHome) return Icons.home_outlined;
    if (reason == StoreBlockReason.lifeStage) return Icons.lock_outline;
    return Icons.account_balance_wallet_outlined;
  }
}
