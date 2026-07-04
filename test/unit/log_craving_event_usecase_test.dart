/// Unit tests for [LogCravingEventUseCase] (plan section 18, "Unit tests").
///
/// Covers the cycle join-or-create rule from plan section 7.8: "A cycle
/// can be created automatically ... or manually when the user notices
/// that the same craving keeps repeating."
library;

import 'package:basirah/core/domain/urge_enums.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_catalog_item.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_cycle.dart';
import 'package:basirah/features/craving_logs/domain/entities/craving_event.dart';
import 'package:basirah/features/craving_logs/domain/repositories/craving_logs_repository.dart';
import 'package:basirah/features/craving_logs/domain/usecases/log_craving_event_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryCravingLogsRepository implements CravingLogsRepository {
  final Map<String, CravingCatalogItem> catalog = <String, CravingCatalogItem>{};
  final Map<String, CravingCycle> cycles = <String, CravingCycle>{};
  final Map<String, CravingEvent> events = <String, CravingEvent>{};

  @override
  Future<void> addCravingCatalogItem(CravingCatalogItem item) async => catalog[item.id] = item;

  @override
  Future<void> addCravingEvent(CravingEvent event) async => events[event.id] = event;

  @override
  Future<void> createCravingCycle(CravingCycle cycle) async => cycles[cycle.id] = cycle;

  @override
  Future<CravingCycle?> findActiveCycleForCatalog(String catalogId) async {
    for (final CravingCycle cycle in cycles.values) {
      if (cycle.primaryCravingCatalogId == catalogId && cycle.status == CycleStatus.active) {
        return cycle;
      }
    }
    return null;
  }

  @override
  Future<CravingCatalogItem?> getCravingCatalogById(String id) async => catalog[id];

  @override
  Future<CravingCycle?> getCravingCycleById(String id) async => cycles[id];

  @override
  Future<List<CravingEvent>> getEventsForCycle(String cycleId) async {
    return events.values.where((CravingEvent e) => e.cravingCycleId == cycleId).toList();
  }

  @override
  Future<CravingEvent?> getLastEventForCycle(String cycleId) async {
    final List<CravingEvent> forCycle = await getEventsForCycle(cycleId);
    if (forCycle.isEmpty) {
      return null;
    }
    forCycle.sort((CravingEvent a, CravingEvent b) => a.occurredAt.compareTo(b.occurredAt));
    return forCycle.last;
  }

  @override
  Future<void> softDeleteCravingCatalogItem(String id) async {
    final CravingCatalogItem? item = catalog[id];
    if (item != null) {
      catalog[id] = item.copyWith(deletedAt: DateTime.now().toUtc());
    }
  }

  @override
  Future<void> updateCravingCatalogItem(CravingCatalogItem item) async => catalog[item.id] = item;

  @override
  Future<void> updateCravingCycle(CravingCycle cycle) async => cycles[cycle.id] = cycle;

  @override
  Stream<List<CravingCatalogItem>> watchActiveCravingCatalog() =>
      Stream<List<CravingCatalogItem>>.value(catalog.values.toList());

  @override
  Stream<CravingCatalogItem?> watchCravingCatalogById(String id) =>
      Stream<CravingCatalogItem?>.value(catalog[id]);

  @override
  Stream<List<CravingCycle>> watchAllCravingCycles({int limit = 100}) =>
      Stream<List<CravingCycle>>.value(cycles.values.toList());

  @override
  Stream<CravingCycle?> watchCravingCycleById(String id) => Stream<CravingCycle?>.value(cycles[id]);

  @override
  Stream<List<CravingEvent>> watchEventsForCycle(String cycleId) =>
      Stream<List<CravingEvent>>.value(events.values.where((CravingEvent e) => e.cravingCycleId == cycleId).toList());

  @override
  Stream<List<CravingEvent>> watchRecentCravingEvents({int limit = 50}) =>
      Stream<List<CravingEvent>>.value(events.values.toList());
}

void main() {
  late _InMemoryCravingLogsRepository repository;
  late LogCravingEventUseCase useCase;

  setUp(() {
    repository = _InMemoryCravingLogsRepository();
    useCase = LogCravingEventUseCase(repository);
  });

  test('logging an event with a catalog id creates a new active cycle', () async {
    final CravingEvent event = await useCase(const LogCravingEventInput(catalogId: 'craving-1'));

    expect(event.cravingCycleId, isNotNull);
    expect(event.sequenceInCycle, 1);
    expect(repository.cycles.values.single.primaryCravingCatalogId, 'craving-1');
    expect(repository.cycles.values.single.status, CycleStatus.active);
  });

  test('a second event for the same catalog joins the existing active cycle', () async {
    final CravingEvent first = await useCase(const LogCravingEventInput(catalogId: 'craving-1'));
    final CravingEvent second = await useCase(const LogCravingEventInput(catalogId: 'craving-1'));

    expect(second.cravingCycleId, first.cravingCycleId);
    expect(second.sequenceInCycle, 2);
    expect(repository.cycles, hasLength(1));
  });

  test('opting out of cycle attachment keeps the event standalone', () async {
    final CravingEvent event = await useCase(
      const LogCravingEventInput(catalogId: 'craving-1', attachToCycle: false),
    );

    expect(event.cravingCycleId, isNull);
    expect(event.sequenceInCycle, isNull);
    expect(repository.cycles, isEmpty);
  });

  test('a free-text event with no catalog id and no explicit cycle is standalone', () async {
    final CravingEvent event =
        await useCase(const LogCravingEventInput(freeTextName: 'Late night snacking'));

    expect(event.cravingCatalogId, isNull);
    expect(event.freeTextName, 'Late night snacking');
    expect(event.cravingCycleId, isNull);
  });

  test('an explicit cycle id joins that cycle directly, bypassing catalog lookup', () async {
    final DateTime t = DateTime.now().toUtc();
    await repository.createCravingCycle(
      CravingCycle(id: 'cycle-x', startedAt: t, createdAt: t, updatedAt: t),
    );

    final CravingEvent event =
        await useCase(const LogCravingEventInput(explicitCycleId: 'cycle-x'));

    expect(event.cravingCycleId, 'cycle-x');
    expect(event.sequenceInCycle, 1);
  });

  test('the outcome and intensity supplied are stored on the event', () async {
    final CravingEvent event = await useCase(
      const LogCravingEventInput(
        catalogId: 'craving-1',
        intensityRating: 8,
        outcome: UrgeOutcome.failed,
      ),
    );

    expect(event.intensityRating, 8);
    expect(event.outcome, UrgeOutcome.failed);
  });
}
