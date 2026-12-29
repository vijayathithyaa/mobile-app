import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fresher_forge/app.dart';
import 'package:fresher_forge/models/etiquette_models.dart';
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
      draftOptions: [
        RoleplayDraftOption(
          label: 'Interrupting',
          text: 'Sorry guys, what did I miss?',
          isRecommended: false,
          feedback: 'Disrupts the room.',
        ),
        RoleplayDraftOption(
          label: 'Concise',
          text: 'Apologies for the delay — happy to catch up from notes.',
          isRecommended: true,
          feedback: 'Respects everyone’s time.',
        ),
      ],
      toneKeywords: ['apologies', 'notes'],
    ),
  ),
  const SituationGuide(
    id: 'sg_2',
    title: 'Slack No-Hello Ask',
    category: EtiquetteCategory.slack,
    workModes: [WorkMode.remote, WorkMode.internship],
    summary: 'Share context in your first Slack message.',
    context: 'Deep-work afternoon.',
    rationale: 'Single-message asks respect async focus.',
    commonMistake: "Sending only 'Hi!' and waiting.",
    betterResponse: 'Include greeting, context, and exact ask.',
    linkedChecklistId: 'dd_2',
    linkedChecklistLabel: 'Async Messaging',
    roleplay: RoleplayData(
      prompt: 'Ask Priya about staging DB.',
      speakerRole: 'Priya',
      speakerCue: 'Draft your message.',
      recommendedTone: 'Clear & appreciative',
      estimatedSeconds: 15,
      audioCueSteps: ['Lead with context'],
      sampleScript: 'Hi Priya — hitting a DB timeout, checked VPN already.',
      draftOptions: [],
      toneKeywords: ['checked', 'context'],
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
  const DoDontRule(
    id: 'dd_2',
    title: 'Async Messaging',
    category: EtiquetteCategory.slack,
    workModes: [WorkMode.remote, WorkMode.internship],
    isHighRisk: true,
    doText: 'Include context and what you tried in one ping.',
    dontText: "Send just 'Hi' and wait.",
    rationale: 'Saves focus time for teammates.',
  ),
];

Widget _buildTestApp() {
  return ProviderScope(
    overrides: [
      situationGuidesProvider.overrideWith((ref) async => _sampleGuides),
      doDontRulesProvider.overrideWith((ref) async => _sampleRules),
    ],
    child: const FresherForgeApp(),
  );
}

void main() {
  testWidgets('FresherForge renders navigation shell and home dashboard',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('FresherForge'), findsOneWidget);
    expect(
        find.text("Most early-career slips aren't technical."), findsOneWidget);
    expect(find.text('Situation Guides'), findsWidgets);
    expect(find.text("Do/Don't Lists"), findsOneWidget);
    expect(find.text('Quizzes'), findsWidgets);
    expect(find.text('Self-Checks'), findsOneWidget);
  });

  testWidgets(
      'Situation Guides detail opens roleplay and deep-links to Do/Don\'t rule',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guides'));
    await tester.pumpAndSettle();

    expect(find.text('Joining a Meeting Late'), findsOneWidget);
    expect(find.text('Slack No-Hello Ask'), findsOneWidget);

    await tester.tap(find.text('Joining a Meeting Late'));
    await tester.pumpAndSettle();

    expect(find.text('Etiquette Rationale'), findsOneWidget);
    expect(find.text('Common Mistake vs. Better Response'), findsOneWidget);
    expect(find.text('Roleplay Rehearsal'), findsOneWidget);

    await tester.tap(find.text('Audio Script'));
    await tester.pumpAndSettle();
    expect(find.text('Sample script to read aloud'), findsOneWidget);

    final deepLinkButton = find.text('Open linked checklist');
    await tester.scrollUntilVisible(
      deepLinkButton,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(deepLinkButton);
    await tester.pumpAndSettle();

    expect(find.text('Linked from: Joining a Meeting Late'), findsOneWidget);
    expect(find.text('Linked rule'), findsOneWidget);
    expect(find.text('Meeting Entry'), findsOneWidget);
  });

  testWidgets('Do/Don\'t screen filters by work mode and pins rules',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text("Do/Don't"));
    await tester.pumpAndSettle();

    expect(find.text('Meeting Entry'), findsOneWidget);
    expect(find.text('Async Messaging'), findsOneWidget);

    // Filter to Internship only -> only Async Messaging remains
    await tester.tap(find.text('Internship'));
    await tester.pumpAndSettle();
    expect(find.text('Async Messaging'), findsOneWidget);
    expect(find.text('Meeting Entry'), findsNothing);

    // Pin the rule for Week 1
    await tester.tap(find.byIcon(Icons.push_pin_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Pinned (1)'), findsOneWidget);
  });
}
