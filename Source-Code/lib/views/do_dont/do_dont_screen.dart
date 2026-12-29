import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/do_dont_viewmodel.dart';
import '../../widgets/do_dont_tile.dart';

/// Do and Don't List screen with color-coded comparison tiles, expandable
/// rationale notes, work-mode filters, Week-1 pinning, and deep-link support.
class DoDontScreen extends ConsumerWidget {
  const DoDontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(doDontRulesProvider);
    final state = ref.watch(doDontViewModelProvider);
    final vm = ref.read(doDontViewModelProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Do/Don't Lists"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              selected: state.showPinnedOnly,
              avatar: Icon(
                state.showPinnedOnly
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                size: 16,
              ),
              label: Text('Pinned (${state.pinnedCount})'),
              onSelected: (_) => vm.toggleShowPinnedOnly(),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.deepLinkSourceTitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link_rounded,
                        size: 18, color: colorScheme.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Linked from: ${state.deepLinkSourceTitle}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Clear highlight',
                      onPressed: vm.clearDeepLinkFocus,
                      icon: Icon(Icons.close_rounded,
                          size: 18, color: colorScheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
            child: Text(
              'Work mode',
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: WorkMode.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final mode = WorkMode.values[index];
                return ChoiceChip(
                  avatar: Icon(mode.icon, size: 16),
                  label: Text(mode.label),
                  selected: state.selectedWorkMode == mode,
                  onSelected: (_) => vm.selectWorkMode(mode),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: EtiquetteCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = EtiquetteCategory.values[index];
                return FilterChip(
                  label: Text(category.label),
                  selected: state.selectedCategory == category,
                  onSelected: (_) => vm.selectCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: rulesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 40, color: colorScheme.error),
                      const SizedBox(height: 10),
                      Text(
                        "Could not load Do/Don't checklist.",
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () => ref.invalidate(doDontRulesProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (rules) {
                final filtered = vm.filter(rules);
                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            state.showPinnedOnly
                                ? Icons.push_pin_outlined
                                : Icons.filter_list_off_rounded,
                            size: 42,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.showPinnedOnly
                                ? 'No pinned rules yet'
                                : 'No rules match these filters',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.showPinnedOnly
                                ? 'Tap the pin icon on any high-risk rule to keep it handy for Week 1.'
                                : 'Try switching work mode or category chips.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final rule = filtered[index];
                    return DoDontTile(
                      rule: rule,
                      isExpanded: state.expandedRuleIds.contains(rule.id),
                      isPinned: state.pinnedRuleIds.contains(rule.id),
                      isHighlighted: state.highlightedRuleId == rule.id,
                      onToggleExpanded: () => vm.toggleExpanded(rule.id),
                      onTogglePin: () => vm.togglePin(rule.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
