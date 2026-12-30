import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fresher_forge/app.dart';
import 'package:fresher_forge/models/etiquette_models.dart';
import 'package:fresher_forge/models/progress_models.dart';
import 'package:fresher_forge/services/local_progress_store.dart';
import 'package:fresher_forge/services/message_polisher_service.dart';
import 'package:fresher_forge/viewmodels/do_dont_viewmodel.dart';
import 'package:fresher_forge/viewmodels/situation_guides_viewmodel.dart';

final _sampleGuides = <SituationGuide>[
  const SituationGuide(
    id: 'sg_1',
    title: 'Joining a Meeting Late',
    category: EtiquetteCategory.meetings,
    workModes: [WorkMode.remote, WorkMode.onsite],
    summary: 'Join quietly without interrupting the agenda.',
    context: 'Sprint planning is underway.',
    rationale: 'Interrupting forces the speaker to repeat context.',
    commonMistake: "Unmuting and saying 'What did I miss?'",
    betterResponse: 'Join muted and catch up from notes after.',
    linkedChecklistId: 'dd_1',
    linkedChecklistLabel: 'Meeting Entry',
    roleplay: RoleplayData(
      prompt: 'You join standup 6 minutes late.',
      speakerRole: 'Team Lead',
      speakerCue: 'We are halfway through blockers.',
      recommendedTone: 'Calm & concise',
      estimatedSeconds: 15,
      audioCueSteps: ['Mute first', 'Stay brief'],
      sampleScript: 'Apologies for the delay — please continue.',
      draftOptions: [],
      toneKeywords: ['apologies', 'notes'],
    ),
  ),
];

final _sampleRules = <DoDontRule>[
  const DoDontRule(
    id: 'dd_1',
    title: 'Meeting Entry',
    category: EtiquetteCategory.meetings,
    workModes: [WorkMode.remote, WorkMode.onsite],
    isHighRisk: true,
    doText: 'Join muted when late and review notes after.',
    dontText: 'Interrupt the speaker to ask for a recap.',
    rationale: 'Protects group momentum.',
  ),
];

final _sampleQuiz = <QuizQuestion>[
  const QuizQuestion(
    id: 'q1',
    ruleId: 'dd_1',
    category: EtiquetteCategory.meetings,
    prompt: 'You join late. Best move?',
    options: ['Interrupt', 'Join muted and catch up after'],
    correctIndex: 1,
    expectedAction: 'Join muted.',
    organizationalImpact: 'Protects group focus.',
  ),
];

Widget _buildTestApp() {
  return ProviderScope(
    overrides: [
      situationGuidesProvider.overrideWith((ref) async => _sampleGuides),
      doDontRulesProvider.overrideWith((ref) async => _sampleRules),
      quizBankProvider.overrideWith((ref) async => _sampleQuiz),
    ],
    child: const FresherForgeApp(),
  );
}

void main() {
  test('MessagePolisherService flags red-flag phrasing', () {
    final result = MessagePolisherService.analyze(
      input: 'Sorry to bother, just checking ASAP if you got a minute?',
      preset: PolisherTonePreset.followUp,
    );
    expect(result.flags.length, greaterThanOrEqualTo(3));
    expect(
      result.flags.any((f) => f.linkedRuleId == 'dd_slack_async'),
      isTrue,
    );
  });

  testWidgets('Quiz engine detects overconfidence traps and shows impact',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quizzes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Short Quiz'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Interrupt'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(find.text('Overconfidence trap flagged!'), findsOneWidget);
    expect(find.text('Organizational impact'), findsOneWidget);
  });

  testWidgets('Self-Checks renders Day-1 Readiness check-in', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Checks'));
    await tester.pumpAndSettle();

    expect(find.text('Day-1 Readiness Check-in'), findsOneWidget);
    expect(find.text('One-tap micro-actions'), findsOneWidget);
  });
}
