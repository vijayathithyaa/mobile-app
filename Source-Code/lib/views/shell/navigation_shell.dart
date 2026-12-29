import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../do_dont/do_dont_screen.dart';
import '../guides/situation_guides_screen.dart';
import '../home/home_dashboard_screen.dart';
import '../quizzes/quizzes_screen.dart';
import '../self_checks/self_checks_screen.dart';

/// Core Material 3 navigation shell backed by Riverpod state.
class NavigationShell extends ConsumerWidget {
  const NavigationShell({super.key});

  static const List<Widget> _pages = [
    HomeDashboardScreen(),
    SituationGuidesScreen(),
    DoDontScreen(),
    QuizzesScreen(),
    SelfChecksScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navState = ref.watch(navigationViewModelProvider);
    final navVm = ref.read(navigationViewModelProvider.notifier);

    return Scaffold(
      body: IndexedStack(
        index: navState.selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navState.selectedIndex,
        onDestinationSelected: navVm.selectIndex,
        destinations: [
          for (final dest in AppDestination.values)
            NavigationDestination(
              icon: Icon(dest.icon),
              selectedIcon: Icon(dest.selectedIcon),
              label: dest.label,
            ),
        ],
      ),
    );
  }
}
