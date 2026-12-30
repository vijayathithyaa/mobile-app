import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/etiquette_models.dart';
import '../models/progress_models.dart';
import '../services/local_progress_store.dart';
import '../services/spaced_repetition_service.dart';

/// Central Riverpod ViewModel for offline progress persistence, spaced
/// repetition schedules, streaks, analytics inputs, and JSON backup/restore.
class ProgressViewModel extends Notifier<OfflineProgressSnapshot> {
  @override
  OfflineProgressSnapshot build() {
    Future.microtask(_hydrate);
    return const OfflineProgressSnapshot();
  }

  Future<void> _hydrate() async {
    final store = ref.read(localProgressStoreProvider);
    final loaded = await store.load();
    state = loaded;
  }

  Future<void> _persist() async {
    await ref.read(localProgressStoreProvider).save(state);
  }

  void markGuideViewed(String guideId) {
    if (state.viewedGuideIds.contains(guideId)) return;
    final updated = Set<String>.from(state.viewedGuideIds)..add(guideId);
    state = state.copyWith(viewedGuideIds: updated);
    _persist();
  }

  void recordQuizAttempt({
    required QuizAttemptRecord attempt,
    required List<ReviewScheduleItem> updatedReviews,
  }) {
    final nextHistory = [attempt, ...state.quizHistory].take(30).toList();
    final mergedQueue = <String, ReviewScheduleItem>{
      for (final item in state.reviewQueue) item.ruleId: item,
      for (final item in updatedReviews) item.ruleId: item,
    };

    final today = _dateOnlyIso(DateTime.now());
    var nextStreak = state.currentStreak;
    if (state.lastActiveDateIso != today) {
      nextStreak += 1;
    }
    final nextBest =
        nextStreak > state.bestStreak ? nextStreak : state.bestStreak;

    state = state.copyWith(
      quizHistory: nextHistory,
      reviewQueue: mergedQueue.values.toList(growable: false),
      currentStreak: nextStreak,
      bestStreak: nextBest,
      lastActiveDateIso: () => today,
    );
    _persist();
  }

  void markReviewCompleted(String ruleId) {
    final updated = state.reviewQueue.map((item) {
      if (item.ruleId != ruleId) return item;
      return SpacedRepetitionService.scheduleReview(
        existing: item,
        ruleId: item.ruleId,
        title: item.title,
        category: EtiquetteCategory.fromKey(item.categoryKey),
        answeredCorrectly: true,
        wasOverconfidenceTrap: false,
      );
    }).toList(growable: false);
    state = state.copyWith(reviewQueue: updated);
    _persist();
  }

  void saveReflection(ReflectionEntry entry) {
    final next = [entry, ...state.reflections].take(30).toList();
    final today = _dateOnlyIso(DateTime.now());
    final nextStreak =
        state.lastActiveDateIso == today ? state.currentStreak : state.currentStreak + 1;
    state = state.copyWith(
      reflections: next,
      currentStreak: nextStreak,
      bestStreak: nextStreak > state.bestStreak ? nextStreak : state.bestStreak,
      lastActiveDateIso: () => today,
    );
    _persist();
  }

  void toggleReminder(bool enabled, {String? timeLabel}) {
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderTimeLabel: timeLabel ?? state.reminderTimeLabel,
    );
    _persist();
  }

  void useStreakRecovery() {
    if (state.streakFreezesAvailable <= 0) return;
    final today = _dateOnlyIso(DateTime.now());
    state = state.copyWith(
      streakFreezesAvailable: state.streakFreezesAvailable - 1,
      currentStreak: state.currentStreak == 0 ? 1 : state.currentStreak,
      lastActiveDateIso: () => today,
    );
    _persist();
  }

  String exportBackupJson() {
    return ref.read(localProgressStoreProvider).exportPrettyJson(state);
  }

  void restoreFromBackupJson(String rawJson) {
    final restored =
        ref.read(localProgressStoreProvider).parseBackupJson(rawJson);
    state = restored;
    _persist();
  }

  List<String> get recentMissedRuleIds {
    final ids = <String>{};
    for (final attempt in state.quizHistory.take(5)) {
      ids.addAll(attempt.missedRuleIds);
    }
    return ids.toList(growable: false);
  }

  List<ReviewScheduleItem> get dueReviews {
    return state.reviewQueue.where((r) => r.isDue).toList(growable: false);
  }

  double get overallQuizAccuracy {
    var correct = 0;
    var total = 0;
    for (final attempt in state.quizHistory) {
      correct += attempt.correctCount;
      total += attempt.totalQuestions;
    }
    return total == 0 ? 0.0 : correct / total;
  }

  Map<EtiquetteCategory, double> get categoryAccuracy {
    final correct = <EtiquetteCategory, int>{};
    final total = <EtiquetteCategory, int>{};
    for (final attempt in state.quizHistory) {
      attempt.categoryCorrect.forEach((key, value) {
        final cat = EtiquetteCategory.fromKey(key);
        correct[cat] = (correct[cat] ?? 0) + value;
      });
      attempt.categoryTotal.forEach((key, value) {
        final cat = EtiquetteCategory.fromKey(key);
        total[cat] = (total[cat] ?? 0) + value;
      });
    }
    final result = <EtiquetteCategory, double>{};
    for (final cat in EtiquetteCategory.values) {
      if (cat == EtiquetteCategory.all) continue;
      final t = total[cat] ?? 0;
      if (t > 0) {
        result[cat] = (correct[cat] ?? 0) / t;
      }
    }
    return result;
  }

  EtiquetteCategory? get weakestCategory {
    final acc = categoryAccuracy;
    if (acc.isEmpty) return null;
    EtiquetteCategory? lowest;
    var lowestScore = 2.0;
    acc.forEach((cat, score) {
      if (score < lowestScore) {
        lowestScore = score;
        lowest = cat;
      }
    });
    return lowest;
  }

  static String _dateOnlyIso(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }
}

final progressViewModelProvider =
    NotifierProvider<ProgressViewModel, OfflineProgressSnapshot>(
  ProgressViewModel.new,
);
