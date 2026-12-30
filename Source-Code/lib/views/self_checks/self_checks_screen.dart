import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/progress_models.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/progress_viewmodel.dart';

/// Self-Check Reflection module with Day-1 Readiness check-in (stress tags,
/// workload anxiety adjustment, one-tap micro-actions), readiness sliders,
/// checklists for punctuality/escalation/communication, spaced-repetition
/// review reminders, and reflection prompts converted from missed quiz concepts.
class SelfChecksScreen extends ConsumerStatefulWidget {
  const SelfChecksScreen({super.key});

  @override
  ConsumerState<SelfChecksScreen> createState() => _SelfChecksScreenState();
}

class _SelfChecksScreenState extends ConsumerState<SelfChecksScreen> {
  double _punctuality = 80;
  double _escalation = 65;
  double _communication = 75;
  double _anxietyLevel = 1; // 0..4
  final Set<String> _selectedStressTags = <String>{'Uncertain'};
  final Set<String> _checkedItems = <String>{};
  final Set<String> _completedMicroActions = <String>{};
  final TextEditingController _noteController = TextEditingController();

  static const List<String> _stressTags = [
    'Overwhelmed',
    'Uncertain',
    'Rushed',
    'Steady',
    'Confident',
  ];

  static const List<String> _microActions = [
    'Write 3 bullet points before your next call',
    'Mute + test mic 2 minutes early',
    'Draft your Slack ask with context before sending',
    'Take 3 slow breaths before replying to feedback',
  ];

  static const List<String> _checklistItems = [
    'Punctuality: Joined or messaged early for meetings',
    'Escalation: Flagged blockers before deadlines slipped',
    'Communication: Sent concise, context-rich Slack/email asks',
    'Feedback: Acknowledged critique with one next step',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _rawReadiness =>
      (_punctuality + _escalation + _communication) / 3.0;

  double get _adjustedReadiness =>
      (_rawReadiness - (_anxietyLevel * 4.0)).clamp(0.0, 100.0);

  void _saveReflection() {
    final entry = ReflectionEntry(
      id: 'ref_${DateTime.now().millisecondsSinceEpoch}',
      timestampIso: DateTime.now().toIso8601String(),
      punctualityScore: _punctuality,
      escalationScore: _escalation,
      communicationScore: _communication,
      checkedItems: _checkedItems.toList(growable: false),
      note: _noteController.text.trim(),
      anxietyLevel: _anxietyLevel.round(),
      stressTags: _selectedStressTags.toList(growable: false),
    );
    ref.read(progressViewModelProvider.notifier).saveReflection(entry);
    _noteController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reflection saved offline.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressViewModelProvider);
    final progressVm = ref.read(progressViewModelProvider.notifier);
    final missedIds = progressVm.recentMissedRuleIds;
    final dueReviews = progressVm.dueReviews;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Self-Checks')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _adjustedReadiness / 100.0,
                          strokeWidth: 6,
                          backgroundColor:
                              colorScheme.surface.withValues(alpha: 0.6),
                        ),
                        Text(
                          '${_adjustedReadiness.round()}%',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Day-1 Readiness Check-in',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Adjusted for workload anxiety (${_rawReadiness.round()}% raw → ${_adjustedReadiness.round()}% adjusted).',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'How are you feeling today?',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in _stressTags)
                FilterChip(
                  label: Text(tag),
                  selected: _selectedStressTags.contains(tag),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedStressTags.add(tag);
                      } else {
                        _selectedStressTags.remove(tag);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Workload anxiety: ${_anxietyLevel.round()}/4',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _anxietyLevel >= 3 ? 'High' : 'Manageable',
                style: textTheme.labelSmall?.copyWith(
                  color: _anxietyLevel >= 3
                      ? AppTheme.accentWarm
                      : AppTheme.accentTeal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: _anxietyLevel,
            min: 0,
            max: 4,
            divisions: 4,
            onChanged: (v) => setState(() => _anxietyLevel = v),
          ),
          Text(
            'One-tap micro-actions',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in _microActions)
                ActionChip(
                  avatar: Icon(
                    _completedMicroActions.contains(action)
                        ? Icons.check_circle_rounded
                        : Icons.bolt_outlined,
                    size: 16,
                    color: _completedMicroActions.contains(action)
                        ? AppTheme.accentTeal
                        : colorScheme.primary,
                  ),
                  label: Text(action),
                  onPressed: () {
                    setState(() {
                      if (!_completedMicroActions.add(action)) {
                        _completedMicroActions.remove(action);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Readiness Sliders',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          _SliderRow(
            label: 'Punctuality',
            value: _punctuality,
            onChanged: (v) => setState(() => _punctuality = v),
          ),
          _SliderRow(
            label: 'Escalation',
            value: _escalation,
            onChanged: (v) => setState(() => _escalation = v),
          ),
          _SliderRow(
            label: 'Communication',
            value: _communication,
            onChanged: (v) => setState(() => _communication = v),
          ),
          const SizedBox(height: 10),
          Text(
            'Daily Habit Checklist',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          for (final item in _checklistItems)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _checkedItems.contains(item),
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _checkedItems.add(item);
                  } else {
                    _checkedItems.remove(item);
                  }
                });
              },
              title: Text(item, style: textTheme.bodySmall),
            ),
          if (missedIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: AppTheme.accentWarm.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tailored prompts from missed quiz concepts',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppTheme.accentWarm,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final id in missedIds.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• How will you handle "$id" differently next time?',
                          style: textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Quick reflection note',
              hintText: 'One win or one moment you want to handle better...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saveReflection,
            icon: const Icon(Icons.save_outlined),
            label: Text(
              'Save check-in (${progress.reflections.length} saved)',
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: progress.reminderEnabled,
                    onChanged: (enabled) => progressVm.toggleReminder(enabled),
                    title: Text(
                      'Daily review reminder (${progress.reminderTimeLabel})',
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      dueReviews.isEmpty
                          ? 'No overdue spaced-repetition items right now.'
                          : '${dueReviews.length} rule(s) due for spaced-repetition review.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  if (dueReviews.isNotEmpty) ...[
                    const Divider(),
                    for (final item in dueReviews.take(3))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          item.lastMissedTrap
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                          color: item.lastMissedTrap
                              ? AppTheme.accentWarm
                              : colorScheme.primary,
                          size: 18,
                        ),
                        title: Text(item.title,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('Interval: ${item.intervalDays}d'),
                        trailing: TextButton(
                          onPressed: () =>
                              progressVm.markReviewCompleted(item.ruleId),
                          child: const Text('Done'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Text('${value.round()}%', style: textTheme.labelMedium),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 100,
          divisions: 10,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
