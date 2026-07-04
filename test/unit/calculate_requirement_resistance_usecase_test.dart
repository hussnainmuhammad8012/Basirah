/// Unit tests for [CalculateRequirementResistanceUseCase] (plan section
/// 18, "Unit tests for scoring functions").
library;

import 'package:basirah/features/requirements/domain/usecases/calculate_requirement_resistance_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const CalculateRequirementResistanceUseCase useCase = CalculateRequirementResistanceUseCase();

  test('a requirement with no negative signals scores 0 and is low resistance', () {
    final RequirementResistanceSnapshot snapshot = useCase(
      procrastinationMinutes: 0,
      procrastinationEventCount: 0,
      failedOrGreyCravingCount: 0,
      averageQualityRating: 10,
      plannedNotCompletedDays: 0,
    );

    expect(snapshot.score, 0);
    expect(snapshot.level, ResistanceLevel.low);
  });

  test('heavy procrastination alone pushes the score toward moderate/high', () {
    final RequirementResistanceSnapshot snapshot = useCase(
      procrastinationMinutes: 180,
      procrastinationEventCount: 5,
      failedOrGreyCravingCount: 0,
      averageQualityRating: null,
      plannedNotCompletedDays: 0,
    );

    // 180/30*5 = 30 (capped), 5*4 = 20 (capped) -> 50.
    expect(snapshot.score, 50);
    expect(snapshot.level, ResistanceLevel.high);
  });

  test('every factor maxed out caps the score at 100 (very high)', () {
    final RequirementResistanceSnapshot snapshot = useCase(
      procrastinationMinutes: 1000,
      procrastinationEventCount: 50,
      failedOrGreyCravingCount: 50,
      averageQualityRating: 0,
      plannedNotCompletedDays: 50,
    );

    expect(snapshot.score, 100);
    expect(snapshot.level, ResistanceLevel.veryHigh);
  });

  test('low average quality-of-time increases resistance even with no other signals', () {
    final RequirementResistanceSnapshot lowQuality = useCase(
      procrastinationMinutes: 0,
      procrastinationEventCount: 0,
      failedOrGreyCravingCount: 0,
      averageQualityRating: 2,
      plannedNotCompletedDays: 0,
    );
    final RequirementResistanceSnapshot highQuality = useCase(
      procrastinationMinutes: 0,
      procrastinationEventCount: 0,
      failedOrGreyCravingCount: 0,
      averageQualityRating: 9,
      plannedNotCompletedDays: 0,
    );

    expect(lowQuality.score, greaterThan(highQuality.score));
  });

  test('resistance level thresholds are inclusive at their lower bound', () {
    expect(
      useCase(
        procrastinationMinutes: 150,
        procrastinationEventCount: 0,
        failedOrGreyCravingCount: 0,
        plannedNotCompletedDays: 0,
      ).level,
      ResistanceLevel.moderate,
    );
  });
}
