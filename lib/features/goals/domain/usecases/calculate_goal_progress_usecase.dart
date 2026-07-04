/// Use case: compute a transparent, rule-based progress percentage and a
/// simple completion-likelihood label for a goal (plan section 7.4).
///
/// The base estimate uses requirement completion ratio and schedule
/// position. Phase 6 (Metrics and Pattern Detection) extended it with
/// three optional signals from plan section 7.4's "Completion likelihood"
/// factor list: worked hours vs. planned hours, failed/grey craving
/// impact, and recent procrastination volume. All three are optional and
/// default to "no data", so existing callers that only pass `goal` and
/// `requirements` keep the exact same behavior as before this extension.
/// The result is always presented as an estimate, not a certainty (plan
/// section 7.4).
library;

import '../../../requirements/domain/entities/requirement.dart';
import '../entities/goal.dart';

enum GoalLikelihoodLabel { onTrack, slightlyAtRisk, highRisk, needsReplanning, notEnoughData }

class GoalProgressSnapshot {
  const GoalProgressSnapshot({
    required this.completionPercent,
    required this.completedRequirements,
    required this.totalRequirements,
    required this.likelihood,
    this.workedMinutesRatio,
    this.failedCravingRatio,
  });

  /// 0-100.
  final double completionPercent;
  final int completedRequirements;
  final int totalRequirements;
  final GoalLikelihoodLabel likelihood;

  /// Actual worked minutes / planned minutes, when both are known and
  /// planned minutes is greater than zero. Null if there is not enough
  /// data to compute it.
  final double? workedMinutesRatio;

  /// Failed-or-grey craving events / total craving events linked to this
  /// goal, when at least one craving event exists. Null otherwise.
  final double? failedCravingRatio;
}

class CalculateGoalProgressUseCase {
  const CalculateGoalProgressUseCase();

  GoalProgressSnapshot call({
    required Goal goal,
    required List<Requirement> requirements,
    int? plannedMinutes,
    int? actualMinutes,
    int failedOrGreyCravingCount = 0,
    int totalCravingCount = 0,
    int recentProcrastinationEventCount = 0,
  }) {
    final double? workedMinutesRatio = (plannedMinutes == null || plannedMinutes <= 0)
        ? null
        : (actualMinutes ?? 0) / plannedMinutes;
    final double? failedCravingRatio =
        totalCravingCount <= 0 ? null : failedOrGreyCravingCount / totalCravingCount;

    if (requirements.isEmpty) {
      return GoalProgressSnapshot(
        completionPercent: 0,
        completedRequirements: 0,
        totalRequirements: 0,
        likelihood: GoalLikelihoodLabel.notEnoughData,
        workedMinutesRatio: workedMinutesRatio,
        failedCravingRatio: failedCravingRatio,
      );
    }

    final int completed = requirements
        .where((Requirement r) =>
            r.status == RequirementStatus.completed ||
            r.status == RequirementStatus.completedLate)
        .length;

    final double percent = (completed / requirements.length) * 100;

    final GoalLikelihoodLabel likelihood = _estimateLikelihood(
      goal: goal,
      completionPercent: percent,
      workedMinutesRatio: workedMinutesRatio,
      failedCravingRatio: failedCravingRatio,
      totalCravingCount: totalCravingCount,
      recentProcrastinationEventCount: recentProcrastinationEventCount,
    );

    return GoalProgressSnapshot(
      completionPercent: percent,
      completedRequirements: completed,
      totalRequirements: requirements.length,
      likelihood: likelihood,
      workedMinutesRatio: workedMinutesRatio,
      failedCravingRatio: failedCravingRatio,
    );
  }

  GoalLikelihoodLabel _estimateLikelihood({
    required Goal goal,
    required double completionPercent,
    double? workedMinutesRatio,
    double? failedCravingRatio,
    int totalCravingCount = 0,
    int recentProcrastinationEventCount = 0,
  }) {
    if (goal.status == GoalStatus.completed) {
      return GoalLikelihoodLabel.onTrack;
    }

    final GoalLikelihoodLabel base = _estimateBaseLikelihood(
      goal: goal,
      completionPercent: completionPercent,
    );

    // Optional signals only ever make the estimate more cautious, never
    // more optimistic than the schedule-based estimate — they represent
    // additional risk the schedule alone cannot see.
    final bool hasRiskSignal =
        (workedMinutesRatio != null && workedMinutesRatio < 0.5) ||
            (totalCravingCount >= 3 && failedCravingRatio != null && failedCravingRatio > 0.5) ||
            recentProcrastinationEventCount >= 5;

    if (!hasRiskSignal) {
      return base;
    }
    return _downgrade(base);
  }

  GoalLikelihoodLabel _downgrade(GoalLikelihoodLabel label) {
    switch (label) {
      case GoalLikelihoodLabel.onTrack:
        return GoalLikelihoodLabel.slightlyAtRisk;
      case GoalLikelihoodLabel.slightlyAtRisk:
        return GoalLikelihoodLabel.highRisk;
      case GoalLikelihoodLabel.highRisk:
        return GoalLikelihoodLabel.needsReplanning;
      case GoalLikelihoodLabel.needsReplanning:
      case GoalLikelihoodLabel.notEnoughData:
        return label;
    }
  }

  GoalLikelihoodLabel _estimateBaseLikelihood({
    required Goal goal,
    required double completionPercent,
  }) {
    if (goal.expectedEndAt == null) {
      return completionPercent >= 50
          ? GoalLikelihoodLabel.onTrack
          : GoalLikelihoodLabel.slightlyAtRisk;
    }

    final DateTime now = DateTime.now();
    if (now.isAfter(goal.expectedEndAt!) && completionPercent < 100) {
      return GoalLikelihoodLabel.needsReplanning;
    }

    if (goal.expectedStartAt == null) {
      return completionPercent >= 50
          ? GoalLikelihoodLabel.onTrack
          : GoalLikelihoodLabel.slightlyAtRisk;
    }

    final int totalPlannedDays = goal.expectedEndAt!.difference(goal.expectedStartAt!).inDays;
    if (totalPlannedDays <= 0) {
      return GoalLikelihoodLabel.onTrack;
    }

    final int elapsedDays = now.difference(goal.expectedStartAt!).inDays.clamp(0, totalPlannedDays);
    final double expectedProgress = (elapsedDays / totalPlannedDays) * 100;

    final double gap = expectedProgress - completionPercent;
    if (gap <= 10) {
      return GoalLikelihoodLabel.onTrack;
    } else if (gap <= 25) {
      return GoalLikelihoodLabel.slightlyAtRisk;
    } else {
      return GoalLikelihoodLabel.highRisk;
    }
  }
}
