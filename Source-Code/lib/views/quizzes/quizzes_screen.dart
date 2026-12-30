import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../models/progress_models.dart';
import '../../services/local_progress_store.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/do_dont_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../viewmodels/quiz_viewmodel.dart';

/// Interactive Short Quiz screen with standard & timed rapid-fire rounds,
/// Guessed vs. Sure confidence ratings, overconfidence traps, targeted
/// questions from pinned rules, streaks, and organizational impact insights.
class QuizzesScreen extends ConsumerWidget {
  const QuizzesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bankAsync = ref.watch(quizBankProvider);
    final rulesAsync = ref.watch(doDontRulesProvider);
    final state = ref.watch(quizViewModelProvider);
    final vm = ref.read(quizViewModelProvider.notifier);
    final progress = ref.watch(progressViewModelProvider);
    final pinnedCount = ref.watch(doDontViewModelProvider).pinnedCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        actions: [
          if (state.phase != QuizPhase.idle)
            TextButton(
              onPressed: vm.resetToIdle,
              child: const Text('Exit'),
            ),
        ],
      ),
      body: bankAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: FilledButton(
            onPressed: () => ref.invalidate(quizBankProvider),
            child: const Text('Retry loading quizzes'),
          ),
        ),
        data: (bank) {
          final rules = rulesAsync.valueOrNull ?? const <DoDontRule>[];
          return switch (state.phase) {
            QuizPhase.idle => _QuizIdleView(
                bankSize: bank.length,
                pinnedCount: pinnedCount,
                attemptCount: progress.quizHistory.length,
                bestStreak: progress.bestStreak,
                onStartStandard: () => vm.startSession(
                  bank: bank,
                  rules: rules,
                  rapidFire: false,
                ),
                onStartRapidFire: () => vm.startSession(
                  bank: bank,
                  rules: rules,
                  rapidFire: true,
                ),
              ),
            QuizPhase.active || QuizPhase.feedback => _QuizQuestionView(
                state: state,
                vm: vm,
                onOpenRule: (ruleId) {
                  ref
                      .read(doDontViewModelProvider.notifier)
                      .focusFromSituation(
                        ruleId: ruleId,
                        situationTitle: 'Quiz Explanation',
                      );
                  ref
                      .read(navigationViewModelProvider.notifier)
                      .selectDestination(AppDestination.doDont);
                },
              ),
            QuizPhase.summary => _QuizSummaryView(
                state: state,
                onPracticeAgain: () => vm.startSession(
                  bank: bank,
                  rules: rules,
                  rapidFire: state.isRapidFire,
                ),
                onOpenReflections: () => ref
                    .read(navigationViewModelProvider.notifier)
                    .selectDestination(AppDestination.selfChecks),
              ),
          };
        },
      ),
    );
  }
}

class _QuizIdleView extends StatelessWidget {
  const _QuizIdleView({
    required this.bankSize,
    required this.pinnedCount,
    required this.attemptCount,
    required this.bestStreak,
    required this.onStartStandard,
    required this.onStartRapidFire,
  });

  final int bankSize;
  final int pinnedCount;
  final int attemptCount;
  final int bestStreak;
  final VoidCallback onStartStandard;
  final VoidCallback onStartRapidFire;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colorScheme.primary, const Color(0xFF1F385E)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PRACTICE INSTINCTS',
                style: textTheme.labelSmall?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Test judgment before real workplace moments',
                style: textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Includes confidence ratings (Guessed vs. Sure) to catch overconfidence traps and schedules weak rules for review.',
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onStartStandard,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: colorScheme.primary,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Short Quiz'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onStartRapidFire,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    icon: const Icon(Icons.timer_outlined, size: 18),
                    label: const Text('Rapid-Fire (12s)'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Bank size',
                value: '$bankSize items',
                icon: Icons.quiz_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Best streak',
                value: '$bestStreak',
                icon: Icons.local_fire_department_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.push_pin_outlined,
                color: AppTheme.accentTeal),
            title: Text(
              pinnedCount > 0
                  ? '$pinnedCount targeted question(s) queued'
                  : 'Pin rules to personalize quizzes',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              pinnedCount > 0
                  ? 'Your pinned Week-1 Do/Don\'t rules will appear first in this quiz.'
                  : 'Bookmarked/pinned Do/Don\'t rules automatically generate targeted questions.',
              style: textTheme.bodySmall,
            ),
          ),
        ),
        if (attemptCount > 0) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.history_rounded, color: colorScheme.primary),
              title: Text(
                '$attemptCount completed session(s) saved offline',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('View trends on the Weekly Analytics screen.'),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 22),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: textTheme.labelSmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant)),
                Text(value,
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({
    required this.state,
    required this.vm,
    required this.onOpenRule,
  });

  final QuizSessionState state;
  final QuizViewModel vm;
  final ValueChanged<String> onOpenRule;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isFeedback = state.phase == QuizPhase.feedback;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            Text(
              'Question ${state.currentIndex + 1} of ${state.questions.length}',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Chip(
              avatar: const Icon(Icons.local_fire_department_rounded,
                  size: 16, color: AppTheme.accentWarm),
              label: Text('Streak ${state.currentStreak}'),
              visualDensity: VisualDensity.compact,
            ),
            if (state.isRapidFire) ...[
              const SizedBox(width: 8),
              Chip(
                avatar: const Icon(Icons.timer_outlined, size: 16),
                label: Text('${state.secondsRemaining}s'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (state.currentIndex + (isFeedback ? 1 : 0)) /
                state.questions.length,
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            Chip(
              label: Text(question.category.label),
              visualDensity: VisualDensity.compact,
            ),
            if (question.isTargeted)
              Chip(
                label: const Text('Targeted from Pinned Rule'),
                backgroundColor: colorScheme.primaryContainer,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          question.prompt,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            text: question.options[i],
            isSelected: state.selectedOptionIndex == i,
            isFeedback: isFeedback,
            isCorrect: i == question.correctIndex,
            onTap: isFeedback ? null : () => vm.selectOption(i),
          ),
          const SizedBox(height: 10),
        ],
        if (!isFeedback) ...[
          const SizedBox(height: 8),
          Text(
            'Confidence check',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SegmentedButton<QuizConfidence>(
            segments: const [
              ButtonSegment(
                value: QuizConfidence.guessed,
                icon: Icon(Icons.help_outline_rounded, size: 16),
                label: Text('Guessed'),
              ),
              ButtonSegment(
                value: QuizConfidence.sure,
                icon: Icon(Icons.verified_outlined, size: 16),
                label: Text('Sure'),
              ),
            ],
            selected: {state.selectedConfidence},
            onSelectionChanged: (s) => vm.selectConfidence(s.first),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed:
                state.selectedOptionIndex == null ? null : vm.submitAnswer,
            child: const Text('Check answer'),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Card(
            color: state.lastAnswerCorrect
                ? AppTheme.accentTeal.withValues(alpha: 0.1)
                : AppTheme.accentWarm.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        state.lastAnswerCorrect
                            ? Icons.check_circle_outline_rounded
                            : Icons.error_outline_rounded,
                        color: state.lastAnswerCorrect
                            ? AppTheme.accentTeal
                            : AppTheme.accentWarm,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.lastAnswerCorrect
                              ? 'Nice judgment!'
                              : state.lastWasTrap
                                  ? 'Overconfidence trap flagged!'
                                  : 'Good learning moment',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: state.lastAnswerCorrect
                                ? AppTheme.accentTeal
                                : AppTheme.accentWarm,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Expected action',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(question.expectedAction,
                      style: textTheme.bodySmall?.copyWith(height: 1.4)),
                  const SizedBox(height: 10),
                  Text(
                    'Organizational impact',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(question.organizationalImpact,
                      style: textTheme.bodySmall?.copyWith(height: 1.4)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: [
                      FilledButton(
                        onPressed: vm.nextQuestion,
                        child: Text(
                          state.currentIndex + 1 >= state.questions.length
                              ? 'See summary'
                              : 'Next question',
                        ),
                      ),
                      if (question.ruleId.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => onOpenRule(question.ruleId),
                          icon: const Icon(Icons.rule_rounded, size: 16),
                          label: const Text('Review rule'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.isSelected,
    required this.isFeedback,
    required this.isCorrect,
    this.onTap,
  });

  final String text;
  final bool isSelected;
  final bool isFeedback;
  final bool isCorrect;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    Color borderColor = colorScheme.outlineVariant;
    Color? fillColor;

    if (isFeedback) {
      if (isCorrect) {
        borderColor = AppTheme.accentTeal;
        fillColor = AppTheme.accentTeal.withValues(alpha: 0.12);
      } else if (isSelected && !isCorrect) {
        borderColor = AppTheme.accentWarm;
        fillColor = AppTheme.accentWarm.withValues(alpha: 0.12);
      }
    } else if (isSelected) {
      borderColor = colorScheme.primary;
      fillColor = colorScheme.primaryContainer.withValues(alpha: 0.45);
    }

    return Card(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: isSelected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
          ),
        ),
      ),
    );
  }
}

class _QuizSummaryView extends StatelessWidget {
  const _QuizSummaryView({
    required this.state,
    required this.onPracticeAgain,
    required this.onOpenReflections,
  });

  final QuizSessionState state;
  final VoidCallback onPracticeAgain;
  final VoidCallback onOpenReflections;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Card(
          color: colorScheme.primaryContainer.withValues(alpha: 0.55),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(Icons.emoji_events_outlined,
                    size: 44, color: colorScheme.primary),
                const SizedBox(height: 10),
                Text(
                  '${state.correctCount} / ${state.questions.length} Correct',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.scorePercent.round()}% accuracy · Best streak ${state.bestStreak}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.warning_amber_rounded,
              color: state.overconfidenceTraps > 0
                  ? AppTheme.accentWarm
                  : AppTheme.accentTeal,
            ),
            title: Text(
              state.overconfidenceTraps > 0
                  ? '${state.overconfidenceTraps} overconfidence trap(s) detected'
                  : 'Zero overconfidence traps',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              state.missedRuleIds.isNotEmpty
                  ? 'Missed rules were scheduled for spaced-repetition review and turned into reflection prompts.'
                  : 'Strong calibration across every question!',
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onOpenReflections,
          icon: const Icon(Icons.checklist_outlined),
          label: const Text('Reflect on missed concepts'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onPracticeAgain,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Run another round'),
        ),
      ],
    );
  }
}
