import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/module_placeholder_screen.dart';

class SelfChecksScreen extends ConsumerWidget {
  const SelfChecksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePlaceholderScreen(
      title: 'Self-Checks',
      subtitle:
          'Interactive pre-flight checklists you can tick off before important calls, demos, emails, and end-of-day handoffs.',
      icon: Icons.checklist_outlined,
      accentColor: const Color(0xFF6B4E9B),
      highlights: const [
        'Before sending an escalation or blocker message',
        '5-minute pre-meeting readiness check',
        'Before sharing a draft or opening a review',
        'End-of-day status update habit check',
      ],
      onBackToHome: () => ref
          .read(navigationViewModelProvider.notifier)
          .selectDestination(AppDestination.home),
    );
  }
}
