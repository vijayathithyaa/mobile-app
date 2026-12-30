import '../models/etiquette_models.dart';
import '../models/progress_models.dart';

/// Spaced-repetition helper (1d -> 3d -> 7d -> 14d -> 30d) for missed rules
/// and overconfidence traps so learners revisit weak areas before joining.
abstract final class SpacedRepetitionService {
  static const List<int> _intervals = [1, 3, 7, 14, 30];

  static ReviewScheduleItem scheduleReview({
    required ReviewScheduleItem? existing,
    required String ruleId,
    required String title,
    required EtiquetteCategory category,
    required bool answeredCorrectly,
    required bool wasOverconfidenceTrap,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    int nextInterval;
    if (!answeredCorrectly || wasOverconfidenceTrap) {
      nextInterval = 1;
    } else if (existing == null) {
      nextInterval = 3;
    } else {
      final currentIndex = _intervals.indexOf(existing.intervalDays);
      if (currentIndex == -1 || currentIndex + 1 >= _intervals.length) {
        nextInterval = _intervals.last;
      } else {
        nextInterval = _intervals[currentIndex + 1];
      }
    }

    final dueDate = DateTime(clock.year, clock.month, clock.day)
        .add(Duration(days: nextInterval));

    return ReviewScheduleItem(
      ruleId: ruleId,
      title: title,
      categoryKey: category.key,
      intervalDays: nextInterval,
      dueDateIso: dueDate.toIso8601String(),
      lastMissedTrap: wasOverconfidenceTrap,
    );
  }
}
