import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/do_dont_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/hero_etiquette_banner.dart';
import '../../widgets/mistake_card.dart';
import '../../widgets/quick_module_card.dart';
import '../../widgets/section_header.dart';
import '../tools/analytics_screen.dart';
import '../tools/backup_summary_screen.dart';
import '../tools/message_polisher_screen.dart';

/// Home dashboard framing common workplace etiquette mistakes with completion
/// rings, weakest-area indicator, tool shortcuts, and quick-access cards.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final homeVm = ref.read(homeViewModelProvider.notifier);
    final navState = ref.watch(navigationViewModelProvider);
    final navVm = ref.read(navigationViewModelProvider.notifier);
    final progress = ref.watch(progressViewModelProvider);
    final progressVm = ref.read(progressViewModelProvider.notifier);
    final pinnedRules = ref.watch(doDontViewModelProvider).pinnedCount;

    final weakest = progressVm.weakestCategory;
    final dueCount = progressVm.dueReviews.length;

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
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _RingMetric(
                              label: 'Guides',
                              progress: (progress.viewedGuideIds.length / 8.0)
                                  .clamp(0.0, 1.0),
                              valueText: '${progress.viewedGuideIds.length}/8',
                              color: const Color(0xFF2C4B7C),
                            ),
                            _RingMetric(
                              label: 'Pinned',
                              progress: (pinnedRules / 10.0).clamp(0.0, 1.0),
                              valueText: '$pinnedRules/10',
                              color: AppTheme.accentTeal,
                            ),
                            _RingMetric(
                              label: 'Quiz Avg',
                              progress: progressVm.overallQuizAccuracy
                                  .clamp(0.0, 1.0),
                              valueText:
                                  '${(progressVm.overallQuizAccuracy * 100).round()}%',
                              color: AppTheme.accentWarm,
                            ),
                            _RingMetric(
                              label: 'Checks',
                              progress: (progress.reflections.length / 5.0)
                                  .clamp(0.0, 1.0),
                              valueText: '${progress.reflections.length}',
                              color: const Color(0xFF6B4E9B),
                            ),
                          ],
                        ),
                        if (weakest != null || dueCount > 0) ...[
                          const Divider(height: 20),
                          Row(
                            children: [
                              const Icon(Icons.track_changes_rounded,
                                  size: 18, color: AppTheme.accentWarm),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  weakest != null
                                      ? 'Weakest area: ${weakest.label}${dueCount > 0 ? " · $dueCount review(s) due" : ""}'
                                      : '$dueCount spaced-repetition review(s) due',
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => navVm
                                    .selectDestination(AppDestination.quizzes),
                                child: const Text('Practice'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.auto_fix_high_outlined, size: 16),
                      label: const Text('Message Polisher'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MessagePolisherScreen(),
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.insights_outlined, size: 16),
                      label: const Text('Analytics'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AnalyticsScreen(),
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.backup_outlined, size: 16),
                      label: const Text('Backup & Share'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const BackupSummaryScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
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

class _RingMetric extends StatelessWidget {
  const _RingMetric({
    required this.label,
    required this.progress,
    required this.valueText,
    required this.color,
  });

  final String label;
  final double progress;
  final String valueText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 5,
                color: color,
                backgroundColor: color.withValues(alpha: 0.14),
              ),
              Text(
                valueText,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
