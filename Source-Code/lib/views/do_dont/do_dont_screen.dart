import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/module_placeholder_screen.dart';

class DoDontScreen extends ConsumerWidget {
  const DoDontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModulePlaceholderScreen(
      title: "Do/Don't Lists",
      subtitle:
          'Side-by-side quick checks so you can sanity-check your message, email, or meeting habits in seconds.',
      icon: Icons.rule_outlined,
      accentColor: const Color(0xFF1F7A6F),
      highlights: const [
        'Slack / Teams chat etiquette before hitting Enter',
        'Email subject lines, CC, and Reply All rules',
        'Video call presence and screen-sharing habits',
        'Office floor, desk, and shared-space manners',
      ],
      onBackToHome: () => ref
          .read(navigationViewModelProvider.notifier)
          .selectDestination(AppDestination.home),
    );
  }
}
