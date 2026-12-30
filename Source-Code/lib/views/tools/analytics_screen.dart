import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/progress_viewmodel.dart';

/// Weekly Readiness Analytics screen featuring accuracy trend bars, category
/// heatmap, streak recovery logic, and quiz vs. reflection correlation.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(progressViewModelProvider);
    final vm = ref.read(progressViewModelProvider.notifier);
    final categoryAcc = vm.categoryAccuracy;
    final recentAttempts = snapshot.quizHistory.take(7).toList().reversed.toList();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final avgReflection = snapshot.reflections.isEmpty
        ? null
        : snapshot.reflections
                .map((r) => r.adjustedReadiness)
                .reduce((a, b) => a + b) /
            snapshot.reflections.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Analytics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      color: AppTheme.accentWarm, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${snapshot.currentStreak}-day streak (Best: ${snapshot.bestStreak})',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${snapshot.streakFreezesAvailable} streak recovery token(s) left',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (snapshot.streakFreezesAvailable > 0)
                    OutlinedButton(
                      onPressed: vm.useStreakRecovery,
                      child: const Text('Recover'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Accuracy Trend (Last 7 Sessions)',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: recentAttempts.isEmpty
                  ? const Text(
                      'Complete a short quiz to start plotting accuracy trends.',
                    )
                  : SizedBox(
                      height: 130,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (var i = 0; i < recentAttempts.length; i++)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${(recentAttempts[i].accuracy * 100).round()}%',
                                  style: textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 22,
                                  height: (recentAttempts[i].accuracy * 85)
                                      .clamp(8.0, 85.0),
                                  decoration: BoxDecoration(
                                    color: recentAttempts[i].accuracy >= 0.75
                                        ? AppTheme.accentTeal
                                        : AppTheme.accentWarm,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('S${i + 1}', style: textTheme.labelSmall),
                              ],
                            ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Category Heatmap',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.9,
            children: [
              for (final cat in EtiquetteCategory.values
                  .where((c) => c != EtiquetteCategory.all))
                _HeatmapTile(
                  category: cat,
                  accuracy: categoryAcc[cat],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.insights_outlined, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Quiz vs. Self-Check Correlation',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    avgReflection == null || snapshot.quizHistory.isEmpty
                        ? 'Log at least one quiz session and one Self-Check reflection to unlock readiness correlation.'
                        : 'Average quiz accuracy is ${(vm.overallQuizAccuracy * 100).round()}% while anxiety-adjusted Self-Check readiness averages ${avgReflection.round()}%. '
                            '${(vm.overallQuizAccuracy * 100) > avgReflection + 12 ? "Your skills are stronger than your confidence — trust your preparation!" : "Keep pairing quick reflections with targeted quizzes for steady calibration."}',
                    style: textTheme.bodySmall?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapTile extends StatelessWidget {
  const _HeatmapTile({
    required this.category,
    required this.accuracy,
  });

  final EtiquetteCategory category;
  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final color = accuracy == null
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : accuracy! >= 0.75
            ? AppTheme.accentTeal.withValues(alpha: 0.18)
            : AppTheme.accentWarm.withValues(alpha: 0.18);
    final labelColor = accuracy == null
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : accuracy! >= 0.75
            ? AppTheme.accentTeal
            : AppTheme.accentWarm;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            category.label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            accuracy == null ? 'No data yet' : '${(accuracy! * 100).round()}%',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
