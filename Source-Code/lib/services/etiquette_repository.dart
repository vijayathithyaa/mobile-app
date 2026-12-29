import 'package:flutter/material.dart';

import '../models/etiquette_models.dart';

/// Offline-first repository providing workplace etiquette seed content.
class EtiquetteRepository {
  const EtiquetteRepository();

  List<QuickModuleCardData> getQuickModules() {
    return const [
      QuickModuleCardData(
        title: 'Situation Guides',
        subtitle: 'Step-by-step playbooks for tricky moments',
        countLabel: '12 scenarios',
        icon: Icons.explore_outlined,
        destination: AppDestination.guides,
        accentColor: Color(0xFF2C4B7C),
      ),
      QuickModuleCardData(
        title: "Do/Don't Lists",
        subtitle: 'Fast comparisons before you speak or send',
        countLabel: '8 checklists',
        icon: Icons.rule_outlined,
        destination: AppDestination.doDont,
        accentColor: Color(0xFF1F7A6F),
      ),
      QuickModuleCardData(
        title: 'Quizzes',
        subtitle: 'Test your instincts on real office dilemmas',
        countLabel: '5 short quizzes',
        icon: Icons.quiz_outlined,
        destination: AppDestination.quizzes,
        accentColor: Color(0xFFD97736),
      ),
      QuickModuleCardData(
        title: 'Self-Checks',
        subtitle: 'Quick habit checks before meetings & demos',
        countLabel: '4 routines',
        icon: Icons.checklist_outlined,
        destination: AppDestination.selfChecks,
        accentColor: Color(0xFF6B4E9B),
      ),
    ];
  }

  List<EtiquetteMistake> getFeaturedMistakes() {
    return const [
      EtiquetteMistake(
        id: 'm1',
        title: 'Sending just "Hi" with no context',
        category: EtiquetteCategory.messaging,
        impact: MistakeImpact.medium,
        mistakeSummary:
            'Pinging a teammate "Hey, got a minute?" and waiting for a reply before stating what you need.',
        whyItMatters:
            'It interrupts their focus twice and forces them to guess urgency.',
        betterApproach:
            'Put your greeting, context, and specific ask in one message so they can respond asynchronously.',
      ),
      EtiquetteMistake(
        id: 'm2',
        title: 'Saying "ok" to detailed feedback',
        category: EtiquetteCategory.feedback,
        impact: MistakeImpact.high,
        mistakeSummary:
            'Responding with a bare "ok" or thumbs-up after a manager shares constructive review notes.',
        whyItMatters:
            'It can look dismissive or leave them unsure whether you understood the takeaway.',
        betterApproach:
            'Thank them briefly, summarize the key change you will make, and mention when you will follow up.',
      ),
      EtiquetteMistake(
        id: 'm3',
        title: 'Joining meetings late without context',
        category: EtiquetteCategory.meetings,
        impact: MistakeImpact.high,
        mistakeSummary:
            'Slipping in 5+ minutes late and asking "What did I miss?" in front of the group.',
        whyItMatters:
            'It derails momentum and makes others repeat what they already covered.',
        betterApproach:
            'Send a quick heads-up beforehand if delayed, join muted, and catch up from notes or chat after.',
      ),
      EtiquetteMistake(
        id: 'm4',
        title: 'Overusing "Reply All" on wide threads',
        category: EtiquetteCategory.email,
        impact: MistakeImpact.medium,
        mistakeSummary:
            'Sending "Thanks!" or personal scheduling details to an entire mailing list.',
        whyItMatters:
            'It creates inbox noise for dozens of people who do not need the update.',
        betterApproach:
            'Reply only to the sender unless the whole group genuinely needs to see your answer.',
      ),
      EtiquetteMistake(
        id: 'm5',
        title: 'Getting defensive during code or work reviews',
        category: EtiquetteCategory.feedback,
        impact: MistakeImpact.high,
        mistakeSummary:
            'Treating critique on a draft or PR as a personal attack instead of shared problem-solving.',
        whyItMatters:
            'Reviewers stop giving candid feedback, which slows down your growth and team trust.',
        betterApproach:
            'Pause, ask clarifying questions, and thank reviewers for spotting edge cases early.',
      ),
      EtiquetteMistake(
        id: 'm6',
        title: 'Booking calendar invites without an agenda',
        category: EtiquetteCategory.meetings,
        impact: MistakeImpact.medium,
        mistakeSummary:
            'Sending a 30-minute invite titled "Sync" with an empty description.',
        whyItMatters:
            'Attendees cannot prepare, so the first 10 minutes are wasted figuring out why you met.',
        betterApproach:
            'Include a clear title, a 2-line goal, and any links or pre-read needed before accepting.',
      ),
    ];
  }
}
