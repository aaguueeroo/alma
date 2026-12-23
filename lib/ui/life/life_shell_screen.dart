import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/core/engine/time_commitment.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/education/education_program.dart';
import 'package:alma/core/models/education/education_prompt.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/app/constants/sizing.dart';
import 'package:alma/app/constants/durations.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/ui/life/event_dialog.dart';
import 'package:alma/ui/life/event_result_dialog.dart';
import 'package:alma/ui/life/social_action_result_dialog.dart';
import 'package:alma/ui/life/education_enroll_dialog.dart';
import 'package:alma/ui/life/job_apply_dialog.dart';
import 'package:alma/core/models/work/job.dart';
import 'package:alma/core/models/work/work_prompt.dart';
import 'package:alma/ui/life/tabs/life_main_tab.dart';
import 'package:alma/ui/life/tabs/work_tab.dart';
import 'package:alma/ui/life/tabs/education_tab.dart';
import 'package:alma/ui/life/tabs/health_tab.dart';
import 'package:alma/ui/life/tabs/relations_tab.dart';
import 'package:alma/ui/life/widgets/time_budget_bar.dart';
import 'package:alma/ui/debug/widgets/debug_app_bar_button.dart';

DebugNavigationContext _debugContextFromTabIndex(int index) {
  switch (index) {
    case 0:
      return DebugNavigationContext.workTab;
    case 1:
      return DebugNavigationContext.educationTab;
    case 2:
      return DebugNavigationContext.lifeTab;
    case 3:
      return DebugNavigationContext.healthTab;
    case 4:
      return DebugNavigationContext.relationsTab;
    default:
      return DebugNavigationContext.lifeTab;
  }
}

class LifeShellScreen extends ConsumerStatefulWidget {
  const LifeShellScreen({super.key});

  @override
  ConsumerState<LifeShellScreen> createState() => _LifeShellScreenState();
}

class _LifeShellScreenState extends ConsumerState<LifeShellScreen> {
  static const int _defaultTabIndex = 2;
  int _currentIndex = _defaultTabIndex;
  late final PageController _pageController;
  bool _isShowingWaiting = false;
  bool _isSummaryOpen = false;

  /// The enrollment the player was told their health doesn't allow yet.
  EducationPrompt? _blockedPrompt;

  /// The enrollment the player left for the year after this one.
  ({EducationPrompt prompt, int year})? _postponed;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _defaultTabIndex);
    // A life can open with something waiting, or already over: the game was
    // closed while it was on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) => _showWaiting());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LifeControllerState lifeState = ref.watch(lifeControllerProvider);
    final Life? life = lifeState.currentLife;
    ref.listen<LifeControllerState>(lifeControllerProvider, (prev, next) {
      if (next.error != null && prev?.error != next.error) {
        final String okLabel = AppLocalizations.of(context)?.ok ?? 'OK';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            action: SnackBarAction(
              label: okLabel,
              onPressed: () {
                ref.read(lifeControllerProvider.notifier).clearError();
              },
            ),
          ),
        );
      }
      _showWaiting();
    });
    if (life == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final LifeState state = life.state;
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: _buildAppBar(context, l10n, state),
        body: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int index) {
                  setState(() => _currentIndex = index);
                },
                children: _buildAllPages(state: state, lifeState: lifeState),
              ),
            ),
            _YearProgressSection(
              timeRemaining: state.timeRemaining,
              onNextYear: () {
                ref.read(lifeControllerProvider.notifier).progressYear();
              },
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(context, l10n),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    LifeState state,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: kIconSize,
            color: colors.onSurface,
          ),
          kHorizontalGap8,
          Text(
            l10n.moneyAmount(state.money),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
      actions: [
        DebugAppBarButton(
          navigationContext: _debugContextFromTabIndex(_currentIndex),
        ),
        IconButton(
          icon: const Icon(Icons.store_outlined),
          tooltip: l10n.store,
          onPressed: () => context.push('/life/store'),
        ),
        IconButton(
          icon: const Icon(Icons.logout_outlined),
          tooltip: l10n.exitLife,
          onPressed: () => _showExitDialog(context, l10n),
        ),
      ],
    );
  }

  List<Widget> _buildAllPages({
    required LifeState state,
    required LifeControllerState lifeState,
  }) {
    return [
      WorkTab(
        key: const ValueKey<int>(0),
        state: state,
        actionsByJobId: ref
            .read(lifeControllerProvider.notifier)
            .getWorkActions(),
        onActionTap: _performAction,
        canPerformAction: (action) =>
            ref.read(lifeControllerProvider.notifier).canPerformAction(action),
        onGetJobTap: () => _showJobApplyDialog(context),
        onQuitJobTap: (String jobId) => _showQuitJobDialog(context, jobId),
        onAskPromotionTap: (String jobId) {
          ref.read(lifeControllerProvider.notifier).requestPromotion(jobId);
        },
        isWorkBlockedByHealth: ref
            .read(lifeControllerProvider.notifier)
            .isWorkBlockedByHealth,
        workPerformancePenalty: ref
            .read(lifeControllerProvider.notifier)
            .workPerformancePenalty,
      ),
      EducationTab(
        key: const ValueKey<int>(1),
        state: state,
        actions: ref
            .read(lifeControllerProvider.notifier)
            .getEducationActions(),
        onActionTap: _performAction,
        canPerformAction: (action) =>
            ref.read(lifeControllerProvider.notifier).canPerformAction(action),
        onEnrollTap: _openEnrollment,
        onDropOutTap: () => ref.read(lifeControllerProvider.notifier).dropOut(),
        canDropOut: ref
            .read(lifeControllerProvider.notifier)
            .canDropOutFromCurrentEnrollment,
        isStudyBlockedByHealth: ref
            .read(lifeControllerProvider.notifier)
            .isStudyBlockedByHealth,
        studyPerformancePenalty: ref
            .read(lifeControllerProvider.notifier)
            .studyPerformancePenalty,
      ),
      LifeMainTab(key: const ValueKey<int>(2), state: state),
      HealthTab(
        key: const ValueKey<int>(3),
        state: state,
        timeRemaining: state.timeRemaining,
        controller: ref.read(lifeControllerProvider.notifier),
      ),
        RelationsTab(
        key: const ValueKey<int>(4),
        lifeName: state.lifeData['name'] as String? ?? 'Unknown',
        relationships: state.socialState?.relationships ?? state.relationships,
        logs: state.logs,
        genericActions: ref
            .read(lifeControllerProvider.notifier)
            .getSocialGenericActions(),
        canPerformAction: (action) =>
            ref.read(lifeControllerProvider.notifier).canPerformAction(action),
        getNpcActions: (String npcId) {
          return ref.read(lifeControllerProvider.notifier).getNpcActions(npcId);
        },
        getPerformedActionsThisYear: (String npcId) {
          return ref
              .read(lifeControllerProvider.notifier)
              .getPerformedActionsThisYear(npcId);
        },
        getRelationshipTypeLabel: (String typeId) {
          return ref
              .read(lifeControllerProvider.notifier)
              .getRelationshipTypeLabel(typeId);
        },
        getIsAttractionAllowed: (String typeId) {
          return ref
              .read(lifeControllerProvider.notifier)
              .isAttractionAllowedForRelationshipType(typeId);
        },
        onGenericActionTap: (action, targetNpcIds) async {
          final result = await ref
              .read(lifeControllerProvider.notifier)
              .performSocialAction(action, targetNpcIds);
          if (!mounted) return;
          if (result != null &&
              result.hadTargets &&
              result.resultDialogText.isNotEmpty) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => SocialActionResultDialog(
                message: result.resultDialogText,
              ),
            );
          }
        },
        onNpcActionTap: (action, npcId) {
          ref.read(lifeControllerProvider.notifier).performSocialAction(
            action,
            [npcId],
          );
        },
      ),
    ];
  }

  NavigationBar _buildBottomNav(BuildContext context, AppLocalizations l10n) {
    return NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: (int index) {
        if (index == _currentIndex) return;
        setState(() => _currentIndex = index);
        _pageController.animateToPage(
          index,
          duration: kDurationNormal,
          curve: Curves.easeInOut,
        );
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.work_outline),
          selectedIcon: const Icon(Icons.work),
          label: l10n.tabWork,
        ),
        NavigationDestination(
          icon: const Icon(Icons.school_outlined),
          selectedIcon: const Icon(Icons.school),
          label: l10n.tabEducation,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: l10n.tabLife,
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_outline),
          selectedIcon: const Icon(Icons.favorite),
          label: l10n.tabHealth,
        ),
        NavigationDestination(
          icon: const Icon(Icons.people_outline),
          selectedIcon: const Icon(Icons.people),
          label: l10n.tabRelations,
        ),
      ],
    );
  }

  void _performAction(GameAction action, {String? workJobId}) {
    ref
        .read(lifeControllerProvider.notifier)
        .performAction(action, workJobContext: workJobId);
  }

  /// Shows what the life is waiting for, one at a time: the event, then the
  /// enrollment, then the news from work, and the summary when the life is
  /// over. It looks at the life and not at what changed in it, so nothing that
  /// waits is ever missed.
  Future<void> _showWaiting() async {
    if (_isShowingWaiting || !mounted) return;
    _isShowingWaiting = true;
    try {
      while (mounted && await _showNextWaiting()) {}
    } finally {
      _isShowingWaiting = false;
    }
  }

  /// False when nothing waits, or when what waits could not be settled.
  Future<bool> _showNextWaiting() async {
    final LifeState? state = ref.read(lifeControllerProvider).currentLife?.state;
    if (state == null) return false;
    if (state.isDead) {
      // It takes the place of the ended life and of whatever is open over it.
      if (!_isSummaryOpen) context.go('/soul/life-summary');
      _isSummaryOpen = true;
      return false;
    }
    _isSummaryOpen = false;
    final GameEvent? event = state.pendingEvent;
    if (event != null) return _showEvent(event);
    final EducationPrompt? enrollment = state.educationState?.pendingPrompt;
    if (enrollment != null) {
      bool isPostponed() =>
          _postponed == (prompt: enrollment, year: state.currentYear);
      if (!isPostponed() && _canStudyNow(enrollment)) {
        await _showEnrollment(enrollment, isWaiting: true);
        return isPostponed() ||
            !ref.read(lifeControllerProvider.notifier).hasEducationPrompt;
      }
    }
    final WorkPrompt? workPrompt = state.workState?.pendingPrompt;
    if (workPrompt == null) return false;
    await _showWorkPrompt(workPrompt);
    return !ref.read(lifeControllerProvider.notifier).hasWorkPrompt;
  }

  Future<bool> _showEvent(GameEvent event) async {
    final int? choiceIndex = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => EventDialog(
        event: event,
        onChoiceSelected: Navigator.of(dialogContext).pop,
      ),
    );
    if (choiceIndex == null || !mounted) return false;
    final EventOutcome? outcome = await ref
        .read(lifeControllerProvider.notifier)
        .resolveEvent(choiceIndex);
    final String resultText = outcome?.resultDialogText ?? '';
    if (resultText.isNotEmpty && mounted) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => EventResultDialog(message: resultText),
      );
    }
    return outcome != null;
  }

  /// Says it once when health doesn't allow it: the enrollment waits until it
  /// does.
  bool _canStudyNow(EducationPrompt enrollment) {
    if (!ref.read(lifeControllerProvider.notifier).isStudyBlockedByHealth) {
      return true;
    }
    if (_blockedPrompt != enrollment) _showStudyBlocked();
    _blockedPrompt = enrollment;
    return false;
  }

  void _showStudyBlocked() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.healthBlocksStudy)),
    );
  }

  /// The enrollment the player asked for.
  void _openEnrollment() {
    final LifeController controller = ref.read(lifeControllerProvider.notifier);
    if (controller.isStudyBlockedByHealth) {
      _showStudyBlocked();
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final List<EducationProgram> programs = controller
        .getAvailableProgramsForEnrollment();
    if (programs.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.noProgramsAvailable)));
      return;
    }
    _showEnrollment(
      EducationPrompt(
        title: l10n.enrollDialogTitle,
        description: l10n.enrollDialogDescription,
        availablePrograms: programs,
        canDecline: true,
      ),
      isWaiting: false,
    );
  }

  /// When the life waits for it, only an answer closes it.
  Future<void> _showEnrollment(
    EducationPrompt prompt, {
    required bool isWaiting,
  }) async {
    final LifeController controller = ref.read(lifeControllerProvider.notifier);
    final LifeState state = ref.read(lifeControllerProvider).currentLife!.state;
    final Future<void> Function()? answer = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => PopScope(
        canPop: !isWaiting,
        child: EducationEnrollDialog(
          prompt: prompt,
          onProgramSelected: (EducationProgram program) =>
              Navigator.of(dialogContext).pop(
                () => _enroll(program, prompt.carryOverPerformance),
              ),
          timeRemaining: state.timeRemaining,
          onDecline: () => Navigator.of(
            dialogContext,
          ).pop(isWaiting ? controller.declineEnrollment : null),
          onPostpone: isWaiting
              ? () {
                  _postponed = (prompt: prompt, year: state.currentYear);
                  Navigator.of(dialogContext).pop();
                }
              : null,
        ),
      ),
    );
    await answer?.call();
  }

  Future<void> _enroll(EducationProgram program, int? performance) async {
    final bool isEnrolled = await ref
        .read(lifeControllerProvider.notifier)
        .enrollInProgram(program, initialPerformance: performance);
    if (isEnrolled || !mounted) return;
    // Anything that broke is told on its own.
    if (ref.read(lifeControllerProvider).error != null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(
            context,
          )!.studyNotEnoughTime(getEducationCommitmentDays()),
        ),
      ),
    );
  }

  void _showJobApplyDialog(BuildContext context) {
    final LifeController controller = ref.read(lifeControllerProvider.notifier);
    final LifeControllerState lifeState = ref.read(lifeControllerProvider);
    if (controller.isWorkBlockedByHealth) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.healthBlocksWork)),
      );
      return;
    }
    final List<Job> jobs = controller.getAvailableJobs();
    final int timeRemaining = lifeState.currentLife?.state.timeRemaining ?? 0;
    showDialog(
      context: context,
      builder: (_) => JobApplyDialog(
        availableJobs: jobs,
        timeRemaining: timeRemaining,
        onJobSelected: (Job job) {
          Navigator.of(context).pop();
          controller.applyToJob(job);
        },
        onDecline: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _showQuitJobDialog(BuildContext context, String jobId) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final LifeControllerState lifeState = ref.read(lifeControllerProvider);
    final String jobName =
        lifeState.currentLife?.state.workState?.currentEmployments
            .where((e) => e.jobId == jobId)
            .firstOrNull
            ?.jobName ??
        '';
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.quitJobConfirmTitle),
        content: Text(l10n.quitJobConfirmMessage(jobName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(lifeControllerProvider.notifier).quitJob(jobId);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }

  /// Only its button closes it.
  Future<void> _showWorkPrompt(WorkPrompt prompt) async {
    final LifeController controller = ref.read(lifeControllerProvider.notifier);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(prompt.title),
          content: Text(prompt.description),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppLocalizations.of(dialogContext)!.ok),
            ),
          ],
        ),
      ),
    );
    await controller.dismissWorkPrompt();
  }

  void _showExitDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.exitLifeConfirmTitle),
        content: Text(l10n.exitLifeConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/soul');
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }
}

class _YearProgressSection extends StatelessWidget {
  const _YearProgressSection({
    required this.timeRemaining,
    required this.onNextYear,
  });

  final int timeRemaining;
  final VoidCallback onNextYear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool hasTimeRemaining = timeRemaining > 0;
    return Container(
      padding: kPaddingAll16,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: kSpacing8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: kSpacing12),
              child: TimeBudgetBar(timeRemaining: timeRemaining),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onNextYear,
                icon: const Icon(Icons.skip_next),
                label: Text(
                  hasTimeRemaining ? l10n.nextYearSkipRemaining : l10n.nextYear,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
