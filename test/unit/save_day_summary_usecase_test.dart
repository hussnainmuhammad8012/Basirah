import 'package:basirah/features/day_planning/domain/entities/day_commitment.dart';
import 'package:basirah/features/day_planning/domain/entities/day_plan.dart';
import 'package:basirah/features/day_planning/domain/entities/day_target.dart';
import 'package:basirah/features/day_planning/domain/entities/work_entry.dart';
import 'package:basirah/features/day_planning/domain/repositories/day_planning_repository.dart';
import 'package:basirah/features/day_planning/domain/usecases/save_day_summary_usecase.dart';
import 'package:basirah/core/errors/result.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryDayPlanningRepository implements DayPlanningRepository {
  final Map<String, DayPlan> _dayPlans = <String, DayPlan>{};

  @override
  Future<void> createDayPlan(
    DayPlan dayPlan, {
    required List<DayTarget> targets,
    required List<DayCommitment> commitments,
  }) async {
    _dayPlans[dayPlan.id] = dayPlan;
  }

  @override
  Future<DayPlan?> getDayPlanForDate(DateTime localDate) async {
    for (final DayPlan plan in _dayPlans.values) {
      if (plan.localDate == localDate) {
        return plan;
      }
    }
    return null;
  }

  @override
  Future<DayPlan?> getDayPlanById(String id) async => _dayPlans[id];

  @override
  Future<DayPlan?> getLatestCompletedDayPlanBefore(DateTime localDate) async => null;

  @override
  Stream<DayPlan?> watchDayPlanById(String id) => Stream<DayPlan?>.value(_dayPlans[id]);

  @override
  Stream<DayPlan?> watchDayPlanForDate(DateTime localDate) => Stream<DayPlan?>.value(null);

  @override
  Future<void> updateDayPlan(DayPlan dayPlan) async => _dayPlans[dayPlan.id] = dayPlan;

  @override
  Stream<List<DayTarget>> watchTargetsForDay(String dayPlanId) =>
      Stream<List<DayTarget>>.value(const <DayTarget>[]);

  @override
  Future<DayTarget?> getTargetForOwner(String dayPlanId, {String? goalId, String? requirementId}) async => null;

  @override
  Future<void> updateDayTarget(DayTarget target) async {}

  @override
  Stream<List<DayCommitment>> watchCommitmentsForDay(String dayPlanId) =>
      Stream<List<DayCommitment>>.value(const <DayCommitment>[]);

  @override
  Future<void> updateDayCommitment(DayCommitment commitment) async {}

  @override
  Stream<List<WorkEntry>> watchWorkEntriesForDay(String dayPlanId) =>
      Stream<List<WorkEntry>>.value(const <WorkEntry>[]);

  @override
  Future<void> addWorkEntry(WorkEntry entry) async {}
}

void main() {
  late _InMemoryDayPlanningRepository repository;
  late SaveDaySummaryUseCase useCase;

  setUp(() {
    repository = _InMemoryDayPlanningRepository();
    useCase = SaveDaySummaryUseCase(repository);
  });

  test('creates a new completed day plan when none exists for the date', () async {
    final DateTime localDate = DateTime(2026, 7, 5);
    final String summary = '{"insert":"Very productive day\\n"}';

    final Result<DayPlan> result = await useCase(
      localDate: localDate,
      summary: summary,
    );

    expect(result.isSuccess, true);
    final DayPlan plan = (result as Success<DayPlan>).value;
    expect(plan.summary, summary);
    expect(plan.status, DayStatus.completed);
    expect(plan.localDate, localDate);

    final DayPlan? stored = await repository.getDayPlanForDate(localDate);
    expect(stored, isNotNull);
    expect(stored!.summary, summary);
  });

  test('updates an existing day plan summary', () async {
    final DateTime localDate = DateTime(2026, 7, 5);
    final DayPlan existingPlan = DayPlan(
      id: 'existing-id',
      localDate: localDate,
      dayType: DayType.singleGoal,
      status: DayStatus.active,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await repository.createDayPlan(existingPlan, targets: const [], commitments: const []);

    final String summary = '{"insert":"Updated summary\\n"}';

    final Result<DayPlan> result = await useCase(
      localDate: localDate,
      summary: summary,
    );

    expect(result.isSuccess, true);
    final DayPlan plan = (result as Success<DayPlan>).value;
    expect(plan.summary, summary);
    expect(plan.status, DayStatus.completed);

    final DayPlan? stored = await repository.getDayPlanById('existing-id');
    expect(stored, isNotNull);
    expect(stored!.summary, summary);
    expect(stored.status, DayStatus.completed);
  });
}
