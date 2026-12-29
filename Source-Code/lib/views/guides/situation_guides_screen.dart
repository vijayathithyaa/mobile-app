import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/module_placeholder_screen.dart';

class SituationGuidesScreen extends ConsumerWidget {
  const SituationGuidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePlaceholderScreen(
      title: 'Situation Guides',
      subtitle:
          'Step-by-step scripts and context for real fresher moments like asking for help, disagreeing respectfully, and recovering from mistakes.',
      icon: Icons.explore_outlined,
      accentColor: const Color(0xFF2C4B7C),
      highlights: const [
        'Asking senior teammates for help without wasting time',
        'Receiving critical feedback in 1:1s and reviews',
        'Speaking up in meetings when you are unsure',
        'Owning up to a missed deadline early',
      ],
      onBackToHome: () => ref
          .read(navigationViewModelProvider.notifier)
          .selectDestination(AppDestination.home),
    );
  }
}
