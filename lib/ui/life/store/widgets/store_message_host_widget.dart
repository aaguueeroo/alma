import 'dart:async';

import 'package:flutter/material.dart';
import 'package:alma/app/constants/durations.dart';

/// Keeps the message of one screen of the store. The screen gives it a place of
/// its own, so it never covers anything, and it goes when the screen is left.
class StoreMessageHostWidget extends StatefulWidget {
  const StoreMessageHostWidget({super.key, required this.builder});

  /// The message is null when there is none.
  final Widget Function(BuildContext context, String? message) builder;

  /// Shows [message] on the screen of [context], in place of any earlier one.
  static void show(BuildContext context, String message) => context
      .findAncestorStateOfType<_StoreMessageHostWidgetState>()!
      ._show(message);

  @override
  State<StoreMessageHostWidget> createState() => _StoreMessageHostWidgetState();
}

class _StoreMessageHostWidgetState extends State<StoreMessageHostWidget> {
  String? _message;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      _timer?.cancel();
      _message = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Builder(builder: (context) => widget.builder(context, _message));

  void _show(String message) {
    _timer?.cancel();
    _timer = Timer(kDurationMessage, () => setState(() => _message = null));
    setState(() => _message = message);
  }
}
