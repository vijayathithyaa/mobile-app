import 'package:flutter/foundation.dart';

import 'etiquette_models.dart';

/// Confidence rating selected before/during quiz submission.
enum QuizConfidence {
  guessed('Guessed'),
  sure('Sure');

  const QuizConfidence(this.label);
  final String label;
}

/// Quiz question model combining JSON bank items and dynamically generated
/// targeted questions from viewed/bookmarked Do/Don't rules.
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.ruleId,
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.expectedAction,
    required this.organizationalImpact,
    this.isTargeted = false,
  });

  final String id;
  final String ruleId;
  final EtiquetteCategory category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String expectedAction;
  final String organizationalImpact;
  final bool isTargeted;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? const []);
    return QuizQuestion(
      id: json['id'] as String? ?? '',
      ruleId: json['ruleId'] as String? ?? '',
      category: EtiquetteCategory.fromKey(json['category'] as String? ?? ''),
      prompt: json['prompt'] as String? ?? '',
      options: rawOptions.map((e) => e.toString()).toList(growable: false),
      correctIndex: json['correctIndex'] as int? ?? 0,
      expectedAction: json['expectedAction'] as String? ?? '',
      organizationalImpact: json['organizationalImpact'] as String? ?? '',
    );
  }
}

/// Persisted summary of a completed quiz session.
@immutable
class QuizAttemptRecord {
  const QuizAttemptRecord({
    required this.id,
    required this.timestampIso,
    required this.totalQuestions,
    required this.correctCount,
    required this.overconfidenceTraps,
    required this.bestStreak,
    required this.isRapidFire,
    required this.missedRuleIds,
    required this.categoryCorrect,
    required this.categoryTotal,
  });

  final String id;
  final String timestampIso;
  final int totalQuestions;
  final int correctCount;
  final int overconfidenceTraps;
  final int bestStreak;
  final bool isRapidFire;
  final List<String> missedRuleIds;
  final Map<String, int> categoryCorrect;
  final Map<String, int> categoryTotal;

  double get accuracy =>
      totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampIso': timestampIso,
        'totalQuestions': totalQuestions,
        'correctCount': correctCount,
        'overconfidenceTraps': overconfidenceTraps,
        'bestStreak': bestStreak,
        'isRapidFire': isRapidFire,
        'missedRuleIds': missedRuleIds,
        'categoryCorrect': categoryCorrect,
        'categoryTotal': categoryTotal,
      };

  factory QuizAttemptRecord.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseMap(String key) {
      final raw = json[key] as Map<String, dynamic>?;
      if (raw == null) return const {};
      return raw.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0));
    }

    return QuizAttemptRecord(
      id: json['id'] as String? ?? '',
      timestampIso: json['timestampIso'] as String? ?? '',
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      overconfidenceTraps: json['overconfidenceTraps'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      isRapidFire: json['isRapidFire'] as bool? ?? false,
      missedRuleIds: ((json['missedRuleIds'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      categoryCorrect: parseMap('categoryCorrect'),
      categoryTotal: parseMap('categoryTotal'),
    );
  }
}

/// Persisted self-check reflection entry.
@immutable
class ReflectionEntry {
  const ReflectionEntry({
    required this.id,
    required this.timestampIso,
    required this.punctualityScore,
    required this.escalationScore,
    required this.communicationScore,
    required this.checkedItems,
    required this.note,
    required this.anxietyLevel,
    required this.stressTags,
  });

  final String id;
  final String timestampIso;
  final double punctualityScore;
  final double escalationScore;
  final double communicationScore;
  final List<String> checkedItems;
  final String note;
  final int anxietyLevel; // 0 (calm) .. 4 (high workload anxiety)
  final List<String> stressTags;

  double get rawReadiness {
    final avg = (punctualityScore + escalationScore + communicationScore) / 3.0;
    return avg.clamp(0.0, 100.0);
  }

  /// Adjusts readiness score slightly based on current workload anxiety.
  double get adjustedReadiness {
    final penalty = anxietyLevel * 4.0;
    return (rawReadiness - penalty).clamp(0.0, 100.0);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampIso': timestampIso,
        'punctualityScore': punctualityScore,
        'escalationScore': escalationScore,
        'communicationScore': communicationScore,
        'checkedItems': checkedItems,
        'note': note,
        'anxietyLevel': anxietyLevel,
        'stressTags': stressTags,
      };

  factory ReflectionEntry.fromJson(Map<String, dynamic> json) {
    return ReflectionEntry(
      id: json['id'] as String? ?? '',
      timestampIso: json['timestampIso'] as String? ?? '',
      punctualityScore: (json['punctualityScore'] as num?)?.toDouble() ?? 70.0,
      escalationScore: (json['escalationScore'] as num?)?.toDouble() ?? 70.0,
      communicationScore:
          (json['communicationScore'] as num?)?.toDouble() ?? 70.0,
      checkedItems: ((json['checkedItems'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      note: json['note'] as String? ?? '',
      anxietyLevel: json['anxietyLevel'] as int? ?? 1,
      stressTags: ((json['stressTags'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
    );
  }
}

/// Spaced-repetition review schedule item for a missed or pinned rule.
@immutable
class ReviewScheduleItem {
  const ReviewScheduleItem({
    required this.ruleId,
    required this.title,
    required this.categoryKey,
    required this.intervalDays,
    required this.dueDateIso,
    required this.lastMissedTrap,
  });

  final String ruleId;
  final String title;
  final String categoryKey;
  final int intervalDays;
  final String dueDateIso;
  final bool lastMissedTrap;

  bool get isDue {
    final due = DateTime.tryParse(dueDateIso);
    if (due == null) return true;
    final now = DateTime.now();
    return !due.isAfter(DateTime(now.year, now.month, now.day, 23, 59));
  }

  Map<String, dynamic> toJson() => {
        'ruleId': ruleId,
        'title': title,
        'categoryKey': categoryKey,
        'intervalDays': intervalDays,
        'dueDateIso': dueDateIso,
        'lastMissedTrap': lastMissedTrap,
      };

  factory ReviewScheduleItem.fromJson(Map<String, dynamic> json) {
    return ReviewScheduleItem(
      ruleId: json['ruleId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      categoryKey: json['categoryKey'] as String? ?? 'meetings',
      intervalDays: json['intervalDays'] as int? ?? 1,
      dueDateIso: json['dueDateIso'] as String? ?? '',
      lastMissedTrap: json['lastMissedTrap'] as bool? ?? false,
    );
  }
}

/// Aggregated offline progress snapshot used by persistence, analytics,
/// home dashboard completion rings, and JSON backup/restore.
@immutable
class OfflineProgressSnapshot {
  const OfflineProgressSnapshot({
    this.viewedGuideIds = const <String>{},
    this.quizHistory = const <QuizAttemptRecord>[],
    this.reflections = const <ReflectionEntry>[],
    this.reviewQueue = const <ReviewScheduleItem>[],
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.streakFreezesAvailable = 1,
    this.lastActiveDateIso,
    this.reminderEnabled = false,
    this.reminderTimeLabel = '09:00 AM',
  });

  final Set<String> viewedGuideIds;
  final List<QuizAttemptRecord> quizHistory;
  final List<ReflectionEntry> reflections;
  final List<ReviewScheduleItem> reviewQueue;
  final int currentStreak;
  final int bestStreak;
  final int streakFreezesAvailable;
  final String? lastActiveDateIso;
  final bool reminderEnabled;
  final String reminderTimeLabel;

  OfflineProgressSnapshot copyWith({
    Set<String>? viewedGuideIds,
    List<QuizAttemptRecord>? quizHistory,
    List<ReflectionEntry>? reflections,
    List<ReviewScheduleItem>? reviewQueue,
    int? currentStreak,
    int? bestStreak,
    int? streakFreezesAvailable,
    String? Function()? lastActiveDateIso,
    bool? reminderEnabled,
    String? reminderTimeLabel,
  }) {
    return OfflineProgressSnapshot(
      viewedGuideIds: viewedGuideIds ?? this.viewedGuideIds,
      quizHistory: quizHistory ?? this.quizHistory,
      reflections: reflections ?? this.reflections,
      reviewQueue: reviewQueue ?? this.reviewQueue,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      streakFreezesAvailable:
          streakFreezesAvailable ?? this.streakFreezesAvailable,
      lastActiveDateIso: lastActiveDateIso != null
          ? lastActiveDateIso()
          : this.lastActiveDateIso,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTimeLabel: reminderTimeLabel ?? this.reminderTimeLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'viewedGuideIds': viewedGuideIds.toList()..sort(),
        'quizHistory': quizHistory.map((e) => e.toJson()).toList(),
        'reflections': reflections.map((e) => e.toJson()).toList(),
        'reviewQueue': reviewQueue.map((e) => e.toJson()).toList(),
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'streakFreezesAvailable': streakFreezesAvailable,
        'lastActiveDateIso': lastActiveDateIso,
        'reminderEnabled': reminderEnabled,
        'reminderTimeLabel': reminderTimeLabel,
      };

  factory OfflineProgressSnapshot.fromJson(Map<String, dynamic> json) {
    return OfflineProgressSnapshot(
      viewedGuideIds: ((json['viewedGuideIds'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toSet(),
      quizHistory: ((json['quizHistory'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(QuizAttemptRecord.fromJson)
          .toList(growable: false),
      reflections: ((json['reflections'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReflectionEntry.fromJson)
          .toList(growable: false),
      reviewQueue: ((json['reviewQueue'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReviewScheduleItem.fromJson)
          .toList(growable: false),
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      streakFreezesAvailable: json['streakFreezesAvailable'] as int? ?? 1,
      lastActiveDateIso: json['lastActiveDateIso'] as String?,
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      reminderTimeLabel: json['reminderTimeLabel'] as String? ?? '09:00 AM',
    );
  }
}
