import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/life/tabs/education_tab.dart';
import 'package:alma/ui/life/tabs/work_tab.dart';
import 'package:alma/ui/life/widgets/log_preview_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/event_fixtures.dart';
import '../../helpers/social_engine_fixture.dart';

/// Everything written on the screen, also in the texts of several styles.
String _textOf(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((RichText t) => t.text.toPlainText())
    .join('\n');

Future<String> _show(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: widget),
    ),
  );
  await tester.pumpAndSettle();
  return _textOf(tester);
}

(LifeState, Relationship) _meet(String typeId) =>
    buildSocialEngine().meetPerson(buildLifeState(), typeId, SeededRandom(3));

void main() {
  testWidgets('the study and work logs say who the player met', (tester) async {
    final (LifeState student, Relationship classmate) = _meet('classmate');
    expect(
      await _show(
        tester,
        EducationTab(
          state: student,
          actions: const [],
          onActionTap: (_) {},
          canPerformAction: (_) => true,
          onEnrollTap: () {},
          onDropOutTap: () {},
          canDropOut: false,
          isStudyBlockedByHealth: false,
          studyPerformancePenalty: 0,
        ),
      ),
      contains('You met ${classmate.npc.name}, a new classmate.'),
    );

    final (LifeState worker, Relationship boss) = _meet('boss');
    expect(
      await _show(
        tester,
        WorkTab(
          state: worker,
          actionsByJobId: const {},
          onActionTap: (_, {workJobId}) {},
          canPerformAction: (_) => true,
          onGetJobTap: () {},
          onQuitJobTap: (_) {},
          onAskPromotionTap: (_) {},
          isWorkBlockedByHealth: false,
          workPerformancePenalty: 0,
        ),
      ),
      contains('You met ${boss.npc.name}, a new boss.'),
    );
  });

  testWidgets("a person's own history names them when they meet", (
    tester,
  ) async {
    final (LifeState state, Relationship person) = _meet('acquaintance');
    expect(
      await _show(
        tester,
        LogPreviewSection(
          title: '',
          emptyMessage: '',
          gameLogs: state.logs,
          relationships: state.knownRelationships,
          contextNpcId: person.npc.id,
        ),
      ),
      contains('You met ${person.npc.name}, a new acquaintance.'),
    );
  });
}
