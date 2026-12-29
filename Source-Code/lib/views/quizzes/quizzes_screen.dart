import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/module_placeholder_screen.dart';

class QuizzesScreen extends ConsumerWidget {
  const QuizzesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePlaceholderScreen(
      title: 'Quizzes',
      subtitle:
          'Short scenario-based multiple-choice quizzes with instant explanations to sharpen your workplace instincts.',
      icon: Icons.quiz_outlined,
      accentColor: const Color(0xFFD97736),
      highlights: const [
        'First-week communication quick quiz',
        'Meeting manners under pressure',
        'Handling review comments professionally',
        'Email tone and escalation dilemmas',
      ],
      onBackToHome: () => ref
          .read(navigationViewModelProvider.notifier)
          .selectDestination(AppDestination.home),
    );
  }
}
