import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/etiquette_models.dart';
import '../services/do_dont_repository.dart';

final doDontRepositoryProvider = Provider<DoDontRepository>(
  (ref) => const DoDontRepository(),
);

final doDontRulesProvider = FutureProvider<List<DoDontRule>>((ref) {
  return ref.watch(doDontRepositoryProvider).loadRules();
});

/// UI state for the Do/Don't List module including work-mode filters,
/// first-week pinned rules, expanded rationales, and deep-link focus.
@immutable
class DoDontState {
  const DoDontState({
    this.selectedWorkMode = WorkMode.all,
    this.selectedCategory = EtiquetteCategory.all,
    this.showPinnedOnly = false,
    this.pinnedRuleIds = const <String>{},
    this.expandedRuleIds = const <String>{},
    this.highlightedRuleId,
    this.deepLinkSourceTitle,
  });

  final WorkMode selectedWorkMode;
  final EtiquetteCategory selectedCategory;
  final bool showPinnedOnly;
  final Set<String> pinnedRuleIds;
  final Set<String> expandedRuleIds;
  final String? highlightedRuleId;
  final String? deepLinkSourceTitle;

  int get pinnedCount => pinnedRuleIds.length;

  DoDontState copyWith({
    WorkMode? selectedWorkMode,
    EtiquetteCategory? selectedCategory,
    bool? showPinnedOnly,
    Set<String>? pinnedRuleIds,
    Set<String>? expandedRuleIds,
    String? Function()? highlightedRuleId,
    String? Function()? deepLinkSourceTitle,
  }) {
    return DoDontState(
      selectedWorkMode: selectedWorkMode ?? this.selectedWorkMode,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      showPinnedOnly: showPinnedOnly ?? this.showPinnedOnly,
      pinnedRuleIds: pinnedRuleIds ?? this.pinnedRuleIds,
      expandedRuleIds: expandedRuleIds ?? this.expandedRuleIds,
      highlightedRuleId: highlightedRuleId != null
          ? highlightedRuleId()
          : this.highlightedRuleId,
      deepLinkSourceTitle: deepLinkSourceTitle != null
          ? deepLinkSourceTitle()
          : this.deepLinkSourceTitle,
    );
  }
}

/// ViewModel managing Do/Don't filters, persistent pinning, and deep links.
class DoDontViewModel extends Notifier<DoDontState> {
  static const String _pinnedPrefsKey = 'fresher_forge_pinned_rules_v1';

  @override
  DoDontState build() {
    Future.microtask(_loadPinnedRules);
    return const DoDontState();
  }

  Future<void> _loadPinnedRules() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_pinnedPrefsKey);
      if (saved != null && saved.isNotEmpty) {
        state = state.copyWith(
          pinnedRuleIds: {...state.pinnedRuleIds, ...saved},
        );
      }
    } catch (_) {
      // Gracefully keep in-memory state if preferences are unavailable.
    }
  }

  Future<void> _persistPinnedRules(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_pinnedPrefsKey, ids.toList()..sort());
    } catch (_) {
      // Ignore persistence errors in non-persistent environments.
    }
  }

  void selectWorkMode(WorkMode mode) {
    if (state.selectedWorkMode == mode) return;
    state = state.copyWith(selectedWorkMode: mode);
  }

  void selectCategory(EtiquetteCategory category) {
    if (state.selectedCategory == category) return;
    state = state.copyWith(selectedCategory: category);
  }

  void toggleShowPinnedOnly() {
    state = state.copyWith(showPinnedOnly: !state.showPinnedOnly);
  }

  void togglePin(String ruleId) {
    final updated = Set<String>.from(state.pinnedRuleIds);
    if (!updated.add(ruleId)) {
      updated.remove(ruleId);
    }
    state = state.copyWith(pinnedRuleIds: updated);
    _persistPinnedRules(updated);
  }

  void toggleExpanded(String ruleId) {
    final updated = Set<String>.from(state.expandedRuleIds);
    if (!updated.add(ruleId)) {
      updated.remove(ruleId);
    }
    state = state.copyWith(expandedRuleIds: updated);
  }

  /// Opens the Do/Don't module focused on the checklist rule linked from a
  /// Situation Guide scenario.
  void focusFromSituation({
    required String ruleId,
    required String situationTitle,
  }) {
    final expanded = Set<String>.from(state.expandedRuleIds)..add(ruleId);
    state = state.copyWith(
      selectedWorkMode: WorkMode.all,
      selectedCategory: EtiquetteCategory.all,
      showPinnedOnly: false,
      expandedRuleIds: expanded,
      highlightedRuleId: () => ruleId,
      deepLinkSourceTitle: () => situationTitle,
    );
  }

  void clearDeepLinkFocus() {
    state = state.copyWith(
      highlightedRuleId: () => null,
      deepLinkSourceTitle: () => null,
    );
  }

  List<DoDontRule> filter(List<DoDontRule> rules) {
    final filtered = rules.where((rule) {
      if (state.showPinnedOnly && !state.pinnedRuleIds.contains(rule.id)) {
        return false;
      }
      if (state.selectedCategory != EtiquetteCategory.all &&
          rule.category != state.selectedCategory) {
        return false;
      }
      if (state.selectedWorkMode != WorkMode.all &&
          !rule.workModes.contains(state.selectedWorkMode)) {
        return false;
      }
      return true;
    }).toList();

    // Bring a deep-linked rule to the very top so users see it immediately.
    final targetId = state.highlightedRuleId;
    if (targetId != null) {
      filtered.sort((a, b) {
        if (a.id == targetId) return -1;
        if (b.id == targetId) return 1;
        return 0;
      });
    }
    return filtered;
  }
}

final doDontViewModelProvider =
    NotifierProvider<DoDontViewModel, DoDontState>(
  DoDontViewModel.new,
);
