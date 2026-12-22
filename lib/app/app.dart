import 'package:flutter/material.dart';
import 'package:alma/app/theme/app_theme.dart';
import 'package:alma/app/router.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/shared/app_text_scale.dart';

class AlmaApp extends StatelessWidget {
  const AlmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Alma',
      theme: AppTheme.obsidianIvory,
      darkTheme: AppTheme.obsidianIvory,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
      builder: (BuildContext context, Widget? child) =>
          AppTextScale(child: child!),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
