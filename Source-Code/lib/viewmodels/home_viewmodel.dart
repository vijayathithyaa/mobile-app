import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/etiquette_models.dart';
import '../services/etiquette_repository.dart';

final etiquetteRepositoryProvider = Provider<EtiquetteRepository>((ref) {
  return const EtiquetteRepository();
});

/// State for the FresherForge home dashboard.
@immutable
class HomeState {
  const HomeState({
    required this.quickModules,
    required this.allMistakes,
    this.selectedCategory = EtiquetteCategory.all,
    this.bookmarkedIds = const <String>{},
    this.expandedMistakeId,
  });

  final List<QuickModuleCardData> quickModules;
  final List<EtiquetteMistake> allMistakes;
  final EtiquetteCategory selectedCategory;
  final Set<String> bookmarkedIds;
  final String? expandedMistakeId;

  List<EtiquetteMistake> get filteredMistakes {
    if (selectedCategory == EtiquetteCategory.all) {
      return allMistakes;
    }
    return allMistakes
        .where((mistake) => mistake.category == selectedCategory)
        .toList(growable: false);
  }

  int get bookmarkedCount => bookmarkedIds.length;

  HomeState copyWith({
    List<QuickModuleCardData>? quickModules,
    List<EtiquetteMistake>? allMistakes,
    EtiquetteCategory? selectedCategory,
    Set<String>? bookmarkedIds,
    String? Function()? expandedMistakeId,
  }) {
    return HomeState(
      quickModules: quickModules ?? this.quickModules,
      allMistakes: allMistakes ?? this.allMistakes,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      expandedMistakeId: expandedMistakeId != null
          ? expandedMistakeId()
          : this.expandedMistakeId,
    );
  }
}

/// ViewModel managing home dashboard filtering, bookmarks, and card expansion.
class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    final repository = ref.watch(etiquetteRepositoryProvider);
    final mistakes = repository.getFeaturedMistakes();
    return HomeState(
      quickModules: repository.getQuickModules(),
      allMistakes: mistakes,
      expandedMistakeId: mistakes.isNotEmpty ? mistakes.first.id : null,
    );
  }

  void selectCategory(EtiquetteCategory category) {
    if (state.selectedCategory == category) return;
    state = state.copyWith(selectedCategory: category);
  }

  void toggleBookmark(String mistakeId) {
    final updated = Set<String>.from(state.bookmarkedIds);
    if (!updated.add(mistakeId)) {
      updated.remove(mistakeId);
    }
    state = state.copyWith(bookmarkedIds: updated);
  }

  void toggleExpanded(String mistakeId) {
    final nextId = state.expandedMistakeId == mistakeId ? null : mistakeId;
    state = state.copyWith(expandedMistakeId: () => nextId);
  }
}

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);
