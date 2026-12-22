import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/app/utils/scaled_text_scaler.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/providers/settings/settings_controller.dart';

/// Applies the player's text size to everything below it. Used once, at the
/// app's root.
class AppTextScale extends ConsumerWidget {
  const AppTextScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double factor = ref.watch(
      settingsControllerProvider.select((AppSettings s) => s.textSize.scale),
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: ScaledTextScaler(
          base: MediaQuery.textScalerOf(context),
          factor: factor,
        ),
      ),
      child: child,
    );
  }
}
