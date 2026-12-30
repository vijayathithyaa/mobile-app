import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/do_dont_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';

/// Offline JSON backup/restore and shareable onboarding summary sheet for
/// mentors or HR cohorts (no cloud account required).
class BackupSummaryScreen extends ConsumerStatefulWidget {
  const BackupSummaryScreen({super.key});

  @override
  ConsumerState<BackupSummaryScreen> createState() =>
      _BackupSummaryScreenState();
}

class _BackupSummaryScreenState extends ConsumerState<BackupSummaryScreen> {
  final TextEditingController _restoreController = TextEditingController();
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _restoreController.dispose();
    super.dispose();
  }

  String _buildMentorSummary() {
    final snapshot = ref.read(progressViewModelProvider);
    final vm = ref.read(progressViewModelProvider.notifier);
    final pinnedCount = ref.read(doDontViewModelProvider).pinnedCount;
    final weakest = vm.weakestCategory?.label ?? 'None yet';

    return [
      'FresherForge — Onboarding Etiquette Summary',
      '• Guides viewed: ${snapshot.viewedGuideIds.length}',
      '• Week-1 pinned rules: $pinnedCount',
      '• Quiz sessions: ${snapshot.quizHistory.length} (${(vm.overallQuizAccuracy * 100).round()}% accuracy)',
      '• Self-check reflections: ${snapshot.reflections.length}',
      '• Current streak: ${snapshot.currentStreak} day(s)',
      '• Focus area to revisit: $weakest',
      '• Spaced reviews due: ${vm.dueReviews.length}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final progressVm = ref.read(progressViewModelProvider.notifier);
    final summaryText = _buildMentorSummary();
    final backupJson = progressVm.exportBackupJson();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Share Summary')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shareable Onboarding Summary',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    summaryText,
                    style: textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: summaryText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mentor summary copied to clipboard.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Copy summary for mentor / HR'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Export Offline JSON Backup',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All guides viewed, quiz attempts, reflections, streaks, and review schedules are stored locally.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: backupJson));
                      setState(() {
                        _isError = false;
                        _statusMessage = 'Backup JSON copied to clipboard.';
                      });
                    },
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Copy JSON backup'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Restore from JSON',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _restoreController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Paste exported FresherForge backup JSON here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () {
              try {
                progressVm.restoreFromBackupJson(_restoreController.text);
                setState(() {
                  _isError = false;
                  _statusMessage = 'Offline progress restored successfully.';
                });
              } catch (e) {
                setState(() {
                  _isError = true;
                  _statusMessage = 'Invalid backup JSON: $e';
                });
              }
            },
            icon: const Icon(Icons.restore_rounded, size: 18),
            label: const Text('Restore backup'),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _statusMessage!,
              style: textTheme.bodySmall?.copyWith(
                color: _isError ? colorScheme.error : colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
