import 'package:flutter/material.dart';
import 'package:alma/app/constants/durations.dart';

/// Shows what was just bought or let go, in place of any earlier message.
void showStoreMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: kDurationMessage),
    );
}
