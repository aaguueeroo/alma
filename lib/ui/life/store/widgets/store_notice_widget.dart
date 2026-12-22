import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// Says why the store can't be used, with a way out when there is one.
class StoreNoticeWidget extends StatelessWidget {
  const StoreNoticeWidget({
    super.key,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final String? label = buttonLabel;
    return Center(
      child: SingleChildScrollView(
        padding: kPaddingScreen,
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (label != null) ...[
              kVerticalGap16,
              OutlinedButton(onPressed: onPressed, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}
