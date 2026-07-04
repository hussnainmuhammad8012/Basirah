/// Unit tests for [LogProcrastinationEventUseCase] (plan section 18,
/// "Unit tests").
///
/// Covers the cycle join-or-create rule from plan section 7.9: "A cycle
/// can be created automatically when multiple procrastination events are
/// logged close together for the same goal/requirement, or manually by
/// the user."
library;

import 'package:basirah/core/domain/urge_enums.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_catalog_item.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_cycle.dart';
import 'package:basirah/features/procrastination_logs/domain/entities/procrastination_event.dart';
import 'package:basirah/features/procrastination_logs/domain/repositories/procrastination_logs_repository.dart';
import 'package:basirah/features/procrastination_logs/domain/usecases/log_procrastination_event_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryProcrastinationLogsRepository implements ProcrastinationLogsRepository {
  final Map<String, ProcrastinationCatalogItem> catalog = <String, ProcrastinationCatalogItem>{};
  final Map<String, ProcrastinationCycle> cycles = <String, ProcrastinationCycle>{};
  final Map<String, ProcrastinationEvent> events = <String, ProcrastinationEvent>{};

  @override
  Future<void> addProcrastinationCatalogItem(ProcrastinationCatalogItem item) async =>
      catalog[item.id] = item;

  @override
  Future<void> addProcrastinationEvent(ProcrastinationEvent event) async => events[event.id] = event;

  @override
  Future<void> createProcrastinationCycle(ProcrastinationCycle cycle) async => cycles[cycle.id] = cycle;

  @override
  Future<ProcrastinationCycle?> findActiveCycleForOwner({String? goalId, String? requirementId}) async {
    for (final ProcrastinationCycle cycle in cycles.values) {
      if (cycle.status == CycleStatus.active &&
          cycle.goalId == goalId &&
          cycle.requirementId == requirementId) {
        return cycle;
      }
    }
    return null;
  }

  @override
  Future<ProcrastinationCatalogItem?> getProcrastinationCatalogById(String id) async => catalog[id];

  @override
  Future<ProcrastinationCycle?> getProcrastinationCycleById(String id) async => cycles[id];

  @override
  Future<List<ProcrastinationEvent>> getEventsForCycle(String cycleId) async {
    return events.values.where((ProcrastinationEvent e) => e.procrastinationCycleId == cycleId).toList();
  }

  @override
  Future<ProcrastinationEvent?> getLastEventForCycle(String cycleId) async {
    final List<ProcrastinationEvent> forCycle = await getEventsForCycle(cycleId);
    if (forCycle.isEmpty) {
      return null;
    }
    forCycle.sort((ProcrastinationEvent a, ProcrastinationEvent b) => a.startedAt.compareTo(b.startedAt));
    return forCycle.last;
  }

  @override
  Future<void> softDeleteProcrastinationCatalogItem(String id) async {
    final ProcrastinationCatalogItem? item = catalog[id];
    if (item != null) {
      catalog[id] = item.copyWith(deletedAt: DateTime.now().toUtc());
    }
  }

  @override
  Future<void> updateProcrastinationCatalogItem(ProcrastinationCatalogItem item) async =>
      catalog[item.id] = item;

  @override
  Future<void> updateProcrastinationCycle(ProcrastinationCycle cycle) async => cycles[cycle.id] = cycle;

  @override
  Stream<List<ProcrastinationCatalogItem>> watchActiveProcrastinationCatalog() =>
      Stream<List<ProcrastinationCatalogItem>>.value(catalog.values.toList());

  @override
  Stream<ProcrastinationCatalogItem?> watchProcrastinationCatalogById(String id) =>
      Stream<ProcrastinationCatalogItem?>.value(catalog[id]);

  @override
  Stream<List<ProcrastinationCycle>> watchAllProcrastinationCycles({int limit = 100}) =>
      Stream<List<ProcrastinationCycle>>.value(cycles.values.toList());

  @override
  Stream<ProcrastinationCycle?> watchProcrastinationCycleById(String id) =>
      Stream<ProcrastinationCycle?>.value(cycles[id]);

  @override
  Stream<List<ProcrastinationEvent>> watchEventsForCycle(String cycleId) => Stream<List<ProcrastinationEvent>>.value(
      events.values.where((ProcrastinationEvent e) => e.procrastinationCycleId == cycleId).toList());

  @override
  Stream<List<ProcrastinationEvent>> watchRecentProcrastinationEvents({int limit = 50}) =>
      Stream<List<ProcrastinationEvent>>.value(events.values.toList());
}

void main() {
  late _InMemoryProcrastinationLogsRepository repository;
  late LogProcrastinationEventUseCase useCase;

  setUp(() {
    repository = _InMemoryProcrastinationLogsRepository();
    useCase = LogProcrastinationEventUseCase(repository);
  });

  test('logging an event with a goal id creates a new active cycle', () async {
    final ProcrastinationEvent event =
        await useCase(const LogProcrastinationEventInput(goalId: 'goal-1'));

    expect(event.procrastinationCycleId, isNotNull);
    expect(event.sequenceInCycle, 1);
    expect(repository.cycles.values.single.goalId, 'goal-1');
  });

  test('a second event for the same goal/requirement joins the existing active cycle', () async {
    final ProcrastinationEvent first = await useCase(
      const LogProcrastinationEventInput(goalId: 'goal-1', requirementId: 'req-1'),
    );
    final ProcrastinationEvent second = await useCase(
      const LogProcrastinationEventInput(goalId: 'goal-1', requirementId: 'req-1'),
    );

    expect(second.procrastinationCycleId, first.procrastinationCycleId);
    expect(second.sequenceInCycle, 2);
    expect(repository.cycles, hasLength(1));
  });

  test('a different requirement under the same goal starts a separate cycle', () async {
    final ProcrastinationEvent first = await useCase(
      const LogProcrastinationEventInput(goalId: 'goal-1', requirementId: 'req-1'),
    );
    final ProcrastinationEvent second = await useCase(
      const LogProcrastinationEventInput(goalId: 'goal-1', requirementId: 'req-2'),
    );

    expect(second.procrastinationCycleId, isNot(first.procrastinationCycleId));
    expect(repository.cycles, hasLength(2));
  });

  test('no goal/requirement and no explicit cycle keeps the event standalone', () async {
    final ProcrastinationEvent event = await useCase(const LogProcrastinationEventInput());

    expect(event.procrastinationCycleId, isNull);
    expect(event.sequenceInCycle, isNull);
    expect(repository.cycles, isEmpty);
  });

  test('ratings and outcome supplied are stored on the event', () async {
    final ProcrastinationEvent event = await useCase(
      const LogProcrastinationEventInput(
        goalId: 'goal-1',
        difficultyRating: 7,
        clarityRating: 3,
        energyRating: 4,
        outcome: ProcrastinationOutcome.returnedToWork,
      ),
    );

    expect(event.difficultyRating, 7);
    expect(event.clarityRating, 3);
    expect(event.energyRating, 4);
    expect(event.outcome, ProcrastinationOutcome.returnedToWork);
  });
}
