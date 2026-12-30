import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/etiquette_models.dart';
import '../models/progress_models.dart';
import '../services/local_progress_store.dart';
import '../services/spaced_repetition_service.dart';
import 'do_dont_viewmodel.dart';
import 'progress_viewmodel.dart';

enum QuizPhase { idle, active, feedback, summary }

@immutable
class QuizSessionState {
  const QuizSessionState({
    this.phase = QuizPhase.idle,
    this.questions = const <QuizQuestion>[],
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.selectedConfidence = QuizConfidence.sure,
    this.isRapidFire = false,
    this.secondsRemaining = 15,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.correctCount = 0,
    this.overconfidenceTraps = 0,
    this.missedRuleIds = const <String>[],
    this.categoryCorrect = const <String, int>{},
    this.categoryTotal = const <String, int>{},
    this.lastAnswerCorrect = false,
    this.lastWasTrap = false,
    this.pendingReviews = const <ReviewScheduleItem>[],
  });

  final QuizPhase phase;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final QuizConfidence selectedConfidence;
  final bool isRapidFire;
  final int secondsRemaining;
  final int currentStreak;
  final int bestStreak;
  final int correctCount;
  final int overconfidenceTraps;
  final List<String> missedRuleIds;
  final Map<String, int> categoryCorrect;
  final Map<String, int> categoryTotal;
  final bool lastAnswerCorrect;
  final bool lastWasTrap;
  final List<ReviewScheduleItem> pendingReviews;

  QuizQuestion? get currentQuestion =>
      currentIndex >= 0 && currentIndex < questions.length
          ? questions[currentIndex]
          : null;

  double get scorePercent =>
      questions.isEmpty ? 0.0 : (correctCount / questions.length) * 100.0;

  QuizSessionState copyWith({
    QuizPhase? phase,
    List<QuizQuestion>? questions,
    int? currentIndex,
    int? Function()? selectedOptionIndex,
    QuizConfidence? selectedConfidence,
    bool? isRapidFire,
    int? secondsRemaining,
    int? currentStreak,
    int? bestStreak,
    int? correctCount,
    int? overconfidenceTraps,
    List<String>? missedRuleIds,
    Map<String, int>? categoryCorrect,
    Map<String, int>? categoryTotal,
    bool? lastAnswerCorrect,
    bool? lastWasTrap,
    List<ReviewScheduleItem>? pendingReviews,
  }) {
    return QuizSessionState(
      phase: phase ?? this.phase,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionIndex: selectedOptionIndex != null
          ? selectedOptionIndex()
          : this.selectedOptionIndex,
      selectedConfidence: selectedConfidence ?? this.selectedConfidence,
      isRapidFire: isRapidFire ?? this.isRapidFire,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      correctCount: correctCount ?? this.correctCount,
      overconfidenceTraps: overconfidenceTraps ?? this.overconfidenceTraps,
      missedRuleIds: missedRuleIds ?? this.missedRuleIds,
      categoryCorrect: categoryCorrect ?? this.categoryCorrect,
      categoryTotal: categoryTotal ?? this.categoryTotal,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
      lastWasTrap: lastWasTrap ?? this.lastWasTrap,
      pendingReviews: pendingReviews ?? this.pendingReviews,
    );
  }
}

/// Quiz state machine supporting standard & timed rapid-fire rounds,
/// Guessed vs. Sure confidence ratings, overconfidence traps, targeted rule
/// generation, streaks, and spaced-repetition scheduling.
class QuizViewModel extends Notifier<QuizSessionState> {
  static const int _rapidFireSeconds = 12;
  Timer? _timer;

  @override
  QuizSessionState build() {
    ref.onDispose(() => _timer?.cancel());
    return const QuizSessionState();
  }

  void startSession({
    required List<QuizQuestion> bank,
    required List<DoDontRule> rules,
    bool rapidFire = false,
    bool prioritizePinned = true,
  }) {
    _timer?.cancel();
    final pinnedIds = ref.read(doDontViewModelProvider).pinnedRuleIds;
    final targeted = prioritizePinned && pinnedIds.isNotEmpty
        ? ref.read(quizRepositoryProvider).buildTargetedQuestions(
              rules: rules,
              pinnedRuleIds: pinnedIds,
            )
        : const <QuizQuestion>[];

    final sessionQuestions = [...targeted, ...bank].take(8).toList();
    state = QuizSessionState(
      phase: QuizPhase.active,
      questions: sessionQuestions,
      isRapidFire: rapidFire,
      secondsRemaining: _rapidFireSeconds,
    );
    if (rapidFire) _startCountdown();
  }

  void selectConfidence(QuizConfidence confidence) {
    if (state.phase != QuizPhase.active) return;
    state = state.copyWith(selectedConfidence: confidence);
  }

  void selectOption(int index) {
    if (state.phase != QuizPhase.active) return;
    state = state.copyWith(selectedOptionIndex: () => index);
  }

  void submitAnswer({bool timedOut = false}) {
    if (state.phase != QuizPhase.active) return;
    final question = state.currentQuestion;
    if (question == null) return;
    _timer?.cancel();

    final isCorrect = !timedOut &&
        state.selectedOptionIndex != null &&
        state.selectedOptionIndex == question.correctIndex;
    final isTrap = !isCorrect && state.selectedConfidence == QuizConfidence.sure;

    final nextStreak = isCorrect ? state.currentStreak + 1 : 0;
    final nextBest =
        nextStreak > state.bestStreak ? nextStreak : state.bestStreak;

    final catKey = question.category.key;
    final nextCatCorrect = Map<String, int>.from(state.categoryCorrect);
    final nextCatTotal = Map<String, int>.from(state.categoryTotal);
    nextCatTotal[catKey] = (nextCatTotal[catKey] ?? 0) + 1;
    if (isCorrect) {
      nextCatCorrect[catKey] = (nextCatCorrect[catKey] ?? 0) + 1;
    }

    final nextMissed = List<String>.from(state.missedRuleIds);
    if (!isCorrect && question.ruleId.isNotEmpty) {
      nextMissed.add(question.ruleId);
    }

    final existingReview = ref
        .read(progressViewModelProvider)
        .reviewQueue
        .where((r) => r.ruleId == question.ruleId)
        .firstOrNull;
    final reviewItem = SpacedRepetitionService.scheduleReview(
      existing: existingReview,
      ruleId: question.ruleId,
      title: question.isTargeted ? question.prompt : question.category.label,
      category: question.category,
      answeredCorrectly: isCorrect,
      wasOverconfidenceTrap: isTrap,
    );

    state = state.copyWith(
      phase: QuizPhase.feedback,
      currentStreak: nextStreak,
      bestStreak: nextBest,
      correctCount: state.correctCount + (isCorrect ? 1 : 0),
      overconfidenceTraps: state.overconfidenceTraps + (isTrap ? 1 : 0),
      missedRuleIds: nextMissed,
      categoryCorrect: nextCatCorrect,
      categoryTotal: nextCatTotal,
      lastAnswerCorrect: isCorrect,
      lastWasTrap: isTrap,
      pendingReviews: [...state.pendingReviews, reviewItem],
    );
  }

  void nextQuestion() {
    if (state.currentIndex + 1 >= state.questions.length) {
      _timer?.cancel();
      final attempt = QuizAttemptRecord(
        id: 'qa_${DateTime.now().millisecondsSinceEpoch}',
        timestampIso: DateTime.now().toIso8601String(),
        totalQuestions: state.questions.length,
        correctCount: state.correctCount,
        overconfidenceTraps: state.overconfidenceTraps,
        bestStreak: state.bestStreak,
        isRapidFire: state.isRapidFire,
        missedRuleIds: state.missedRuleIds,
        categoryCorrect: state.categoryCorrect,
        categoryTotal: state.categoryTotal,
      );
      ref.read(progressViewModelProvider.notifier).recordQuizAttempt(
            attempt: attempt,
            updatedReviews: state.pendingReviews,
          );
      state = state.copyWith(phase: QuizPhase.summary);
      return;
    }

    state = state.copyWith(
      phase: QuizPhase.active,
      currentIndex: state.currentIndex + 1,
      selectedOptionIndex: () => null,
      selectedConfidence: QuizConfidence.sure,
      secondsRemaining: _rapidFireSeconds,
    );
    if (state.isRapidFire) _startCountdown();
  }

  void resetToIdle() {
    _timer?.cancel();
    state = const QuizSessionState();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.phase != QuizPhase.active) {
        timer.cancel();
        return;
      }
      if (state.secondsRemaining <= 1) {
        timer.cancel();
        submitAnswer(timedOut: true);
      } else {
        state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
      }
    });
  }
}

final quizViewModelProvider =
    NotifierProvider<QuizViewModel, QuizSessionState>(
  QuizViewModel.new,
);
