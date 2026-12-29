import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../viewmodels/situation_guides_viewmodel.dart';
import 'situation_detail_screen.dart';

/// JSON-backed Situation Guides browser with search, category filter chips,
/// and navigation to scenario details with roleplay rehearsals.
class SituationGuidesScreen extends ConsumerStatefulWidget {
  const SituationGuidesScreen({super.key});

  @override
  ConsumerState<SituationGuidesScreen> createState() =>
      _SituationGuidesScreenState();
}

class _SituationGuidesScreenState extends ConsumerState<SituationGuidesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guidesAsync = ref.watch(situationGuidesProvider);
    final filterState = ref.watch(situationGuidesViewModelProvider);
    final filterVm = ref.read(situationGuidesViewModelProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Situation Guides'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search meetings, emails, Slack, feedback...',
              elevation: const WidgetStatePropertyAll(0),
              leading: const Icon(Icons.search_rounded),
              trailing: filterState.searchQuery.isEmpty
                  ? null
                  : [
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          filterVm.clearSearch();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
              onChanged: filterVm.updateSearchQuery,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: EtiquetteCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = EtiquetteCategory.values[index];
                return FilterChip(
                  selected: filterState.selectedCategory == category,
                  label: Text(category.label),
                  onSelected: (_) => filterVm.selectCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: guidesAsync.when(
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
                        'Could not load situation guides.',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () => ref.invalidate(situationGuidesProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (guides) {
                final filtered = filterVm.filter(guides);
                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 42, color: colorScheme.onSurfaceVariant),
                          const SizedBox(height: 10),
                          Text(
                            'No matching scenarios',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try clearing your search or switching category chips.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              filterVm.clearSearch();
                              filterVm.selectCategory(EtiquetteCategory.all);
                            },
                            child: const Text('Reset filters'),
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
                    final guide = filtered[index];
                    return _SituationGuideCard(
                      guide: guide,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SituationDetailScreen(guide: guide),
                          ),
                        );
                      },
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

class _SituationGuideCard extends StatelessWidget {
  const _SituationGuideCard({
    required this.guide,
    required this.onTap,
  });

  final SituationGuide guide;
  final VoidCallback onTap;

  IconData _categoryIcon(EtiquetteCategory category) {
    return switch (category) {
      EtiquetteCategory.meetings => Icons.groups_outlined,
      EtiquetteCategory.email => Icons.mail_outline_rounded,
      EtiquetteCategory.slack => Icons.forum_outlined,
      EtiquetteCategory.feedback => Icons.feedback_outlined,
      EtiquetteCategory.all => Icons.explore_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _categoryIcon(guide.category),
                          size: 14,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          guide.category.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.record_voice_over_outlined,
                      size: 16, color: colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Roleplay',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                guide.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                guide.summary,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tap for rationale, mistake vs. fix & rehearsal',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded,
                      size: 18, color: colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
