import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/do_dont_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/roleplay_rehearsal_panel.dart';

enum _Perspective { fresher, manager, buddy }

/// Scenario detail view explaining etiquette rationale, Manager/Buddy
/// perspective toggle, Common Mistake vs. Better Response comparison,
/// audio/text roleplay rehearsals, and deep-linking to the Do/Don't rule.
class SituationDetailScreen extends ConsumerStatefulWidget {
  const SituationDetailScreen({
    super.key,
    required this.guide,
  });

  final SituationGuide guide;

  @override
  ConsumerState<SituationDetailScreen> createState() =>
      _SituationDetailScreenState();
}

class _SituationDetailScreenState extends ConsumerState<SituationDetailScreen> {
  _Perspective _perspective = _Perspective.fresher;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(progressViewModelProvider.notifier)
          .markGuideViewed(widget.guide.id);
    });
  }

  String _perspectiveCopy() {
    final guide = widget.guide;
    return switch (_perspective) {
      _Perspective.fresher => guide.rationale,
      _Perspective.manager =>
        'Manager lens: Senior leads watch for predictable habits here. ${guide.rationale} Showing ownership early lowers supervision overhead and builds promotion trust.',
      _Perspective.buddy =>
        'Buddy lens: Peers appreciate teammates who protect focus time. ${guide.betterResponse}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.category.label),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(
                label: Text(guide.category.label),
                visualDensity: VisualDensity.compact,
                backgroundColor: colorScheme.primaryContainer,
              ),
              for (final mode in guide.workModes)
                Chip(
                  avatar: Icon(mode.icon, size: 15),
                  label: Text(mode.label),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            guide.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            guide.summary,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place_outlined,
                      color: colorScheme.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scenario context',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          guide.context,
                          style: textTheme.bodySmall?.copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
                      Icon(Icons.psychology_outlined,
                          color: colorScheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Etiquette Rationale',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<_Perspective>(
                    segments: const [
                      ButtonSegment(
                        value: _Perspective.fresher,
                        label: Text('Fresher'),
                      ),
                      ButtonSegment(
                        value: _Perspective.manager,
                        label: Text('Manager'),
                      ),
                      ButtonSegment(
                        value: _Perspective.buddy,
                        label: Text('Buddy'),
                      ),
                    ],
                    selected: {_perspective},
                    onSelectionChanged: (s) =>
                        setState(() => _perspective = s.first),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _perspectiveCopy(),
                    style: textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Common Mistake vs. Better Response',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          _ComparisonCard(
            label: 'Common Mistake',
            icon: Icons.close_rounded,
            color: AppTheme.accentWarm,
            text: guide.commonMistake,
          ),
          const SizedBox(height: 10),
          _ComparisonCard(
            label: 'Better Response',
            icon: Icons.check_rounded,
            color: AppTheme.accentTeal,
            text: guide.betterResponse,
          ),
          const SizedBox(height: 20),
          RoleplayRehearsalPanel(roleplay: guide.roleplay),
          const SizedBox(height: 20),
          if (guide.linkedChecklistId.isNotEmpty)
            Card(
              color: colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.rule_rounded,
                            color: AppTheme.accentTeal, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "Linked Do/Don't Checklist",
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Jump straight to “${guide.linkedChecklistLabel}” and pin it for your first week.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        ref
                            .read(doDontViewModelProvider.notifier)
                            .focusFromSituation(
                              ruleId: guide.linkedChecklistId,
                              situationTitle: guide.title,
                            );
                        ref
                            .read(navigationViewModelProvider.notifier)
                            .selectDestination(AppDestination.doDont);
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Open linked checklist'),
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

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.text,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
