/// Use case: compute a transparent, rule-based "resistance score" for a
/// requirement (plan section 7.5, "Resistance score").
///
/// Like [CalculateGoalProgressUseCase] in the goals feature, this is a
/// pure function over pre-aggregated numbers rather than something that
/// queries the database itself — callers fetch the aggregates via
/// `MetricsDao` (procrastination minutes/events, failed-or-grey craving
/// events while working on it, average quality-of-time rating, and days
/// planned but not completed) and pass them in. This keeps the scoring
/// rule itself fully unit-testable without a database.
library;

enum ResistanceLevel { low, moderate, high, veryHigh }

class RequirementResistanceSnapshot {
  const RequirementResistanceSnapshot({required this.score, required this.level});

  /// 0-100. Higher means the requirement has shown more resistance
  /// (avoidance, procrastination, failed cravings while working on it).
  final int score;
  final ResistanceLevel level;
}

class CalculateRequirementResistanceUseCase {
  const CalculateRequirementResistanceUseCase();

  RequirementResistanceSnapshot call({
    required int procrastinationMinutes,
    required int procrastinationEventCount,
    required int failedOrGreyCravingCount,
    double? averageQualityRating,
    required int plannedNotCompletedDays,
  }) {
    // Every factor is capped individually so no single dimension can
    // dominate the score, and the whole thing stays legible: the user (or
    // a future report) can always see which factors contributed.
    final double minutesPoints = (procrastinationMinutes / 30 * 5).clamp(0, 30);
    final double eventPoints = (procrastinationEventCount * 4).clamp(0, 20).toDouble();
    final double cravingPoints = (failedOrGreyCravingCount * 5).clamp(0, 20).toDouble();
    final double qualityPoints =
        averageQualityRating == null ? 0 : (((10 - averageQualityRating) / 10) * 20).clamp(0, 20);
    final double plannedNotCompletedPoints = (plannedNotCompletedDays * 5).clamp(0, 10).toDouble();

    final int score = (minutesPoints + eventPoints + cravingPoints + qualityPoints + plannedNotCompletedPoints)
        .clamp(0, 100)
        .round();

    return RequirementResistanceSnapshot(score: score, level: _levelFor(score));
  }

  ResistanceLevel _levelFor(int score) {
    if (score >= 75) {
      return ResistanceLevel.veryHigh;
    } else if (score >= 50) {
      return ResistanceLevel.high;
    } else if (score >= 25) {
      return ResistanceLevel.moderate;
    }
    return ResistanceLevel.low;
  }
}
