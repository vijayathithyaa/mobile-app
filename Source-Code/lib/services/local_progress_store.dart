import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/etiquette_models.dart';
import '../models/progress_models.dart';

/// Loads quiz questions from the offline JSON bank and generates targeted
/// questions from viewed/bookmarked Do/Don't rules.
class QuizRepository {
  const QuizRepository({this.assetPath = 'assets/data/quiz_questions.json'});

  final String assetPath;

  Future<List<QuizQuestion>> loadBank() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestion.fromJson)
        .toList(growable: false);
  }

  /// Dynamically converts pinned/bookmarked Do/Don't rules into targeted MCQs.
  List<QuizQuestion> buildTargetedQuestions({
    required List<DoDontRule> rules,
    required Set<String> pinnedRuleIds,
  }) {
    final targets = rules.where((r) => pinnedRuleIds.contains(r.id)).toList();
    return targets.map((rule) {
      return QuizQuestion(
        id: 'targeted_${rule.id}',
        ruleId: rule.id,
        category: rule.category,
        prompt: 'Pinned Week-1 rule — "${rule.title}": which habit is expected?',
        options: [
          rule.dontText,
          rule.doText,
          'Skip follow-ups unless asked twice.',
          'Wait until Friday to mention any issue.',
        ],
        correctIndex: 1,
        expectedAction: rule.doText,
        organizationalImpact: rule.rationale,
        isTargeted: true,
      );
    }).toList(growable: false);
  }
}

/// Zero-codegen offline local progress store backed by SharedPreferences JSON.
/// Designed as a clean storage boundary so Drift or Hive can replace the
/// backend later without altering ViewModels.
class LocalProgressStore {
  static const String _storageKey = 'fresher_forge_progress_v1';

  Future<OfflineProgressSnapshot> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return const OfflineProgressSnapshot();
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return OfflineProgressSnapshot.fromJson(map);
    } catch (_) {
      return const OfflineProgressSnapshot();
    }
  }

  Future<void> save(OfflineProgressSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(snapshot.toJson()));
    } catch (_) {
      // Fail softly in headless/test environments.
    }
  }

  String exportPrettyJson(OfflineProgressSnapshot snapshot) {
    return const JsonEncoder.withIndent('  ').convert(snapshot.toJson());
  }

  OfflineProgressSnapshot parseBackupJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup JSON must be an object.');
    }
    return OfflineProgressSnapshot.fromJson(decoded);
  }
}

final localProgressStoreProvider = Provider<LocalProgressStore>(
  (ref) => LocalProgressStore(),
);

final quizRepositoryProvider = Provider<QuizRepository>(
  (ref) => const QuizRepository(),
);

final quizBankProvider = FutureProvider<List<QuizQuestion>>((ref) {
  return ref.watch(quizRepositoryProvider).loadBank();
});
