import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/etiquette_models.dart';
import '../services/situation_guide_repository.dart';

final situationGuideRepositoryProvider = Provider<SituationGuideRepository>(
  (ref) => const SituationGuideRepository(),
);

final situationGuidesProvider = FutureProvider<List<SituationGuide>>((ref) {
  return ref.watch(situationGuideRepositoryProvider).loadGuides();
});

/// Filter state for the Situation Guides list screen.
@immutable
class SituationGuidesFilterState {
  const SituationGuidesFilterState({
    this.searchQuery = '',
    this.selectedCategory = EtiquetteCategory.all,
  });

  final String searchQuery;
  final EtiquetteCategory selectedCategory;

  SituationGuidesFilterState copyWith({
    String? searchQuery,
    EtiquetteCategory? selectedCategory,
  }) {
    return SituationGuidesFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

/// ViewModel managing Situation Guides search and category chip filtering.
class SituationGuidesViewModel extends Notifier<SituationGuidesFilterState> {
  @override
  SituationGuidesFilterState build() => const SituationGuidesFilterState();

  void updateSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    if (state.searchQuery.isEmpty) return;
    state = state.copyWith(searchQuery: '');
  }

  void selectCategory(EtiquetteCategory category) {
    if (state.selectedCategory == category) return;
    state = state.copyWith(selectedCategory: category);
  }

  List<SituationGuide> filter(List<SituationGuide> guides) {
    final query = state.searchQuery.trim().toLowerCase();
    return guides.where((guide) {
      final matchesCategory = state.selectedCategory == EtiquetteCategory.all ||
          guide.category == state.selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return guide.title.toLowerCase().contains(query) ||
          guide.summary.toLowerCase().contains(query) ||
          guide.context.toLowerCase().contains(query) ||
          guide.rationale.toLowerCase().contains(query) ||
          guide.category.label.toLowerCase().contains(query);
    }).toList(growable: false);
  }
}

final situationGuidesViewModelProvider =
    NotifierProvider<SituationGuidesViewModel, SituationGuidesFilterState>(
  SituationGuidesViewModel.new,
);
