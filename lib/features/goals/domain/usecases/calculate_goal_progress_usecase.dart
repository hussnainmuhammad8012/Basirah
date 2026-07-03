/// Use case: compute a transparent, rule-based progress percentage and a
/// simple completion-likelihood label for a goal (plan section 7.4).
///
/// This is an intentionally simple first implementation using only
/// requirement completion ratio and schedule position. It should be
/// extended in Phase 6 (Metrics and Pattern Detection) with worked hours,
/// craving/procrastination impact, and consistency trend once those
/// modules exist. The result is always presented as an estimate, not a
/// certainty (plan section 7.4, "Completion likelihood").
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
  });

  /// 0-100.
  final double completionPercent;
  final int completedRequirements;
  final int totalRequirements;
  final GoalLikelihoodLabel likelihood;
}

class CalculateGoalProgressUseCase {
  const CalculateGoalProgressUseCase();

  GoalProgressSnapshot call({
    required Goal goal,
    required List<Requirement> requirements,
  }) {
    if (requirements.isEmpty) {
      return const GoalProgressSnapshot(
        completionPercent: 0,
        completedRequirements: 0,
        totalRequirements: 0,
        likelihood: GoalLikelihoodLabel.notEnoughData,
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
    );

    return GoalProgressSnapshot(
      completionPercent: percent,
      completedRequirements: completed,
      totalRequirements: requirements.length,
      likelihood: likelihood,
    );
  }

  GoalLikelihoodLabel _estimateLikelihood({
    required Goal goal,
    required double completionPercent,
  }) {
    if (goal.status == GoalStatus.completed) {
      return GoalLikelihoodLabel.onTrack;
    }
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
