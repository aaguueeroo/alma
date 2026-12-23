import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Takes every tap for the time of a double tap, so the second tap on something
/// that closes never lands on what was behind it.
class TapShieldWidget extends StatelessWidget {
  const TapShieldWidget._({required this.onEnd});

  final VoidCallback onEnd;

  /// Covers the screen of [context] and goes by itself.
  static void show(BuildContext context) {
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => TapShieldWidget._(
        onEnd: () => entry
          ..remove()
          ..dispose(),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: kDoubleTapTimeout,
      onEnd: onEnd,
      builder: (_, _, Widget? child) => child!,
      child: const AbsorbPointer(child: SizedBox.expand()),
    );
  }
}
