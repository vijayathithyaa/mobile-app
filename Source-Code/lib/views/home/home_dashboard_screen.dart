import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/hero_etiquette_banner.dart';
import '../../widgets/mistake_card.dart';
import '../../widgets/quick_module_card.dart';
import '../../widgets/section_header.dart';

/// Home dashboard framing common workplace etiquette mistakes with quick-access
/// cards for Situation Guides, Do/Don't Lists, Quizzes, and Self-Checks.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final homeVm = ref.read(homeViewModelProvider.notifier);
    final navState = ref.watch(navigationViewModelProvider);
    final navVm = ref.read(navigationViewModelProvider.notifier);

    final themeIcon = switch (navState.themeMode) {
      ThemeMode.system => Icons.brightness_auto_outlined,
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
    };

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filteredMistakes = homeState.filteredMistakes;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.work_outline_rounded,
                        color: colorScheme.onPrimaryContainer,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FresherForge',
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            'Workplace etiquette, minus the awkward slips',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Switch theme (${navState.themeMode.name})',
                      onPressed: navVm.cycleThemeMode,
                      icon: Icon(themeIcon),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: HeroEtiquetteBanner(
                  totalMistakes: homeState.allMistakes.length,
                  savedCount: homeState.bookmarkedCount,
                  onExploreGuides: () =>
                      navVm.selectDestination(AppDestination.guides),
                  onStartSelfCheck: () =>
                      navVm.selectDestination(AppDestination.selfChecks),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
              sliver: SliverToBoxAdapter(
                child: const SectionHeader(
                  title: 'Quick Practice',
                  subtitle: 'Jump straight into a module',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.04,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final module = homeState.quickModules[index];
                    return QuickModuleCard(
                      data: module,
                      onTap: () => navVm.selectDestination(module.destination),
                    );
                  },
                  childCount: homeState.quickModules.length,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Etiquette Mistakes to Avoid',
                  subtitle: 'Tap any card for why it hurts & what to do',
                  trailing: Text(
                    '${filteredMistakes.length} items',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: EtiquetteCategory.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = EtiquetteCategory.values[index];
                    final isSelected = homeState.selectedCategory == category;
                    return FilterChip(
                      selected: isSelected,
                      label: Text(category.label),
                      onSelected: (_) => homeVm.selectCategory(category),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              sliver: SliverList.separated(
                itemCount: filteredMistakes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final mistake = filteredMistakes[index];
                  return MistakeCard(
                    mistake: mistake,
                    isExpanded: homeState.expandedMistakeId == mistake.id,
                    isBookmarked: homeState.bookmarkedIds.contains(mistake.id),
                    onToggleExpanded: () => homeVm.toggleExpanded(mistake.id),
                    onToggleBookmark: () => homeVm.toggleBookmark(mistake.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
