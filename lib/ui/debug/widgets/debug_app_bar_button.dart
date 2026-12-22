import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/core/models/settings/app_settings.dart';
import 'package:alma/providers/settings/settings_controller.dart';

enum DebugNavigationContext {
  mainMenu,
  lifeTab,
  workTab,
  educationTab,
  healthTab,
  relationsTab,
}

/// Opens the debug screens. Renders nothing unless the player turned it on in
/// Settings.
class DebugAppBarButton extends ConsumerWidget {
  const DebugAppBarButton({super.key, required this.navigationContext});

  final DebugNavigationContext navigationContext;

  String get _route {
    switch (navigationContext) {
      case DebugNavigationContext.mainMenu:
      case DebugNavigationContext.lifeTab:
        return '/debug';
      case DebugNavigationContext.workTab:
        return '/debug/work';
      case DebugNavigationContext.educationTab:
        return '/debug/education';
      case DebugNavigationContext.healthTab:
        return '/debug/health';
      case DebugNavigationContext.relationsTab:
        return '/debug/social';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isShown = ref.watch(
      settingsControllerProvider.select((AppSettings s) => s.showDebugButton),
    );
    if (!isShown) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.bug_report_outlined),
      tooltip: 'Debug',
      onPressed: () => context.push(_route),
    );
  }
}
