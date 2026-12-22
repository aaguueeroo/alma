import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/widgets/log_preview_section.dart';

/// The filters of the log of a whole life, one per type of log.
List<LogPreviewFilterOption> buildLifeLogFilterOptions(AppLocalizations l10n) {
  return [
    LogPreviewFilterOption(label: l10n.filterAll),
    LogPreviewFilterOption(label: l10n.filterLife, category: LogCategory.life),
    LogPreviewFilterOption(
      label: l10n.filterEducation,
      category: LogCategory.education,
    ),
    LogPreviewFilterOption(label: l10n.work, category: LogCategory.work),
    LogPreviewFilterOption(
      label: l10n.filterHealth,
      category: LogCategory.health,
    ),
    LogPreviewFilterOption(
      label: l10n.filterSocial,
      category: LogCategory.social,
    ),
    LogPreviewFilterOption(
      label: l10n.storeLogFilter,
      category: LogCategory.store,
    ),
    LogPreviewFilterOption(
      label: l10n.filterEvent,
      category: LogCategory.event,
    ),
  ];
}
