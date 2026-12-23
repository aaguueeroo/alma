import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/app/theme/theme_data.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/life_template.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/providers/soul/soul_controller.dart';
import 'package:alma/ui/shared/back_button_leading.dart';
import 'package:alma/ui/debug/widgets/debug_app_bar_button.dart';

class LifeSelectionScreen extends ConsumerStatefulWidget {
  const LifeSelectionScreen({super.key});

  @override
  ConsumerState<LifeSelectionScreen> createState() =>
      _LifeSelectionScreenState();
}

class _LifeSelectionScreenState extends ConsumerState<LifeSelectionScreen> {
  /// While a life is being created, another tap would create a second one.
  bool _isStarting = false;

  @override
  Widget build(BuildContext context) {
    final soulState = ref.watch(soulControllerProvider);
    final List<LifeTemplate> templates = soulState.lifeTemplates;
    final l10n = AppLocalizations.of(context)!;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final padding =
        themeExt?.screenPadding ??
        const EdgeInsets.symmetric(horizontal: 24, vertical: 24);
    final mutedColor =
        themeExt?.mutedColor ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButtonLeading(fallbackRoute: '/soul'),
        title: Text(l10n.chooseLife),
        actions: const [
          DebugAppBarButton(navigationContext: DebugNavigationContext.mainMenu),
        ],
      ),
      body: templates.isEmpty
          ? Center(
              child: Text(
                'No life templates available',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: mutedColor),
              ),
            )
          : ListView.builder(
              padding: padding,
              itemCount: templates.length,
              itemBuilder: (BuildContext context, int index) {
                final LifeTemplate template = templates[index];
                return _LifeTemplateCard(
                  template: template,
                  onTap: () => _confirmAndStart(template),
                );
              },
            ),
    );
  }

  Future<void> _confirmAndStart(LifeTemplate template) async {
    if (_isStarting) return;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.startLife),
        content: Text('Start life as "${template.name}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (isConfirmed != true || !mounted || _isStarting) return;
    _isStarting = true;
    try {
      final LifeController lifeController = ref.read(
        lifeControllerProvider.notifier,
      );
      final Life life = await ref
          .read(soulControllerProvider.notifier)
          .startLife(template);
      await lifeController.loadLife(life);
      if (mounted) unawaited(context.push('/life'));
    } finally {
      _isStarting = false;
    }
  }
}

class _LifeTemplateCard extends StatelessWidget {
  const _LifeTemplateCard({required this.template, required this.onTap});

  final LifeTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final radius = themeExt?.radiusDefault ?? 12.0;
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = themeExt?.accentColor ?? colorScheme.secondary;
    final mutedColor = themeExt?.mutedColor ?? colorScheme.onSurfaceVariant;
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                template.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              kVerticalGap8,
              Text(
                template.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              kVerticalGap8,
              Row(
                children: <Widget>[
                  Icon(Icons.public, size: 16, color: mutedColor),
                  kHorizontalGap4,
                  Text(
                    template.country,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: mutedColor),
                  ),
                ],
              ),
              kVerticalGap4,
              Text(
                template.familyBackground,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
              kVerticalGap12,
              Text(
                l10n.skills,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              kVerticalGap4,
              _SkillsSummary(skills: template.startingSkills),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillsSummary extends StatelessWidget {
  const _SkillsSummary({required this.skills});

  final SkillSet skills;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeExt = Theme.of(context).extension<AppThemeExtension>();
    final mutedColor =
        themeExt?.mutedColor ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final List<String> parts = <String>[
      '${l10n.intelligence}: ${skills.intelligence}',
      '${l10n.creativity}: ${skills.creativity}',
      '${l10n.communication}: ${skills.communication}',
      '${l10n.emotionalStability}: ${skills.emotionalStability}',
      '${l10n.fitness}: ${skills.fitness}',
    ];
    return Text(
      parts.join(' • '),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
    );
  }
}
