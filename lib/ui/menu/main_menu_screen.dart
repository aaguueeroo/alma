import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/theme/theme_data.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/debug/widgets/debug_app_bar_button.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(soulControllerProvider.notifier).loadSouls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSavedSouls = ref.watch(
      soulControllerProvider.select((SoulState s) => s.souls.isNotEmpty),
    );
    final l10n = AppLocalizations.of(context)!;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final colorScheme = Theme.of(context).colorScheme;
    final padding =
        themeExt?.screenPadding ??
        const EdgeInsets.symmetric(horizontal: 24, vertical: 24);
    final sectionGap = themeExt?.sectionGap ?? 28.0;
    return Scaffold(
      appBar: AppBar(
        actions: const [
          DebugAppBarButton(navigationContext: DebugNavigationContext.mainMenu),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: padding,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Image.asset(
                    'assets/images/logo/alma_logo.png',
                    width: kHomeLogoSize,
                    height: kHomeLogoSize,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: sectionGap),
                  Text(
                    l10n.appTitle,
                    style:
                        themeExt?.narrativeHeadlineLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ) ??
                        Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                  ),
                  SizedBox(height: sectionGap * 0.5),
                  Text(
                    'A Soul\'s Journey',
                    style:
                        themeExt?.narrativeTitleMedium.copyWith(
                          color: themeExt.mutedColor,
                        ) ??
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  SizedBox(height: sectionGap * 1.5),
                  if (hasSavedSouls) ...<Widget>[
                    _MenuButton(
                      label: l10n.continueSoul,
                      onPressed: () => context.push('/save-slots'),
                    ),
                    SizedBox(height: sectionGap),
                  ],
                  _MenuButton(
                    label: l10n.createNewSoul,
                    onPressed: () => context.push('/create-soul'),
                  ),
                  SizedBox(height: sectionGap),
                  _MenuButton(
                    label: l10n.archive,
                    onPressed: () => context.push('/achievements'),
                  ),
                  SizedBox(height: sectionGap),
                  _MenuButton(
                    label: l10n.settings,
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final radius = themeExt?.radiusDefault ?? 12.0;
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
