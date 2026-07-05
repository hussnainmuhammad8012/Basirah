/// Riverpod providers wiring the day planning feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../data/repositories/day_planning_repository_impl.dart';
import '../../domain/entities/day_commitment.dart';
import '../../domain/usecases/save_day_summary_usecase.dart';
import '../../domain/entities/day_plan.dart';
import '../../domain/entities/day_target.dart';
import '../../domain/entities/work_entry.dart';
import '../../domain/repositories/day_planning_repository.dart';
import '../../domain/usecases/complete_end_of_day_usecase.dart';
import '../../domain/usecases/log_work_entry_usecase.dart';
import '../../domain/usecases/start_day_usecase.dart';
import '../../domain/usecases/update_day_commitment_usecase.dart';
import '../../domain/usecases/update_day_target_usecase.dart';
import '../../../day_to_day_tasks/presentation/controllers/day_to_day_tasks_providers.dart';

final Provider<DayPlanningRepository> dayPlanningRepositoryProvider =
    Provider<DayPlanningRepository>(
  (Ref ref) => DayPlanningRepositoryImpl(ref.watch(daysDaoProvider)),
);

final Provider<StartDayUseCase> startDayUseCaseProvider = Provider<StartDayUseCase>(
  (Ref ref) => StartDayUseCase(
    ref.watch(dayPlanningRepositoryProvider),
    ref.watch(dayToDayTasksRepositoryProvider),
  ),
);

final Provider<LogWorkEntryUseCase> logWorkEntryUseCaseProvider = Provider<LogWorkEntryUseCase>(
  (Ref ref) => LogWorkEntryUseCase(ref.watch(dayPlanningRepositoryProvider)),
);

final Provider<UpdateDayCommitmentUseCase> updateDayCommitmentUseCaseProvider =
    Provider<UpdateDayCommitmentUseCase>(
  (Ref ref) => UpdateDayCommitmentUseCase(ref.watch(dayPlanningRepositoryProvider)),
);

final Provider<UpdateDayTargetUseCase> updateDayTargetUseCaseProvider =
    Provider<UpdateDayTargetUseCase>(
  (Ref ref) => UpdateDayTargetUseCase(ref.watch(dayPlanningRepositoryProvider)),
);

final Provider<CompleteEndOfDayUseCase> completeEndOfDayUseCaseProvider =
    Provider<CompleteEndOfDayUseCase>(
  (Ref ref) => CompleteEndOfDayUseCase(ref.watch(dayPlanningRepositoryProvider)),
);

final StreamProviderFamily<DayPlan?, String> dayPlanByIdProvider =
    StreamProvider.family<DayPlan?, String>(
  (Ref ref, String dayPlanId) => ref.watch(dayPlanningRepositoryProvider).watchDayPlanById(dayPlanId),
);

final StreamProviderFamily<DayPlan?, DateTime> dayPlanForDateProvider =
    StreamProvider.family<DayPlan?, DateTime>(
  (Ref ref, DateTime localDate) =>
      ref.watch(dayPlanningRepositoryProvider).watchDayPlanForDate(localDate),
);

/// Convenience provider for "today's" day plan (or null if none started).
final StreamProvider<DayPlan?> todayDayPlanProvider = StreamProvider<DayPlan?>(
  (Ref ref) => ref
      .watch(dayPlanningRepositoryProvider)
      .watchDayPlanForDate(DateTimeUtils.localDateOnly(DateTime.now())),
);

/// The most recent completed day plan before today, used for the
/// next-day reminder (plan section 7.6).
final FutureProvider<DayPlan?> yesterdayReminderProvider = FutureProvider<DayPlan?>(
  (Ref ref) => ref
      .watch(dayPlanningRepositoryProvider)
      .getLatestCompletedDayPlanBefore(DateTimeUtils.localDateOnly(DateTime.now())),
);

final StreamProviderFamily<List<DayTarget>, String> targetsForDayProvider =
    StreamProvider.family<List<DayTarget>, String>(
  (Ref ref, String dayPlanId) =>
      ref.watch(dayPlanningRepositoryProvider).watchTargetsForDay(dayPlanId),
);

final StreamProviderFamily<List<DayCommitment>, String> commitmentsForDayProvider =
    StreamProvider.family<List<DayCommitment>, String>(
  (Ref ref, String dayPlanId) =>
      ref.watch(dayPlanningRepositoryProvider).watchCommitmentsForDay(dayPlanId),
);

final StreamProviderFamily<List<WorkEntry>, String> workEntriesForDayProvider =
    StreamProvider.family<List<WorkEntry>, String>(
  (Ref ref, String dayPlanId) =>
      ref.watch(dayPlanningRepositoryProvider).watchWorkEntriesForDay(dayPlanId),
);

final Provider<SaveDaySummaryUseCase> saveDaySummaryUseCaseProvider = Provider<SaveDaySummaryUseCase>(
  (Ref ref) => SaveDaySummaryUseCase(ref.watch(dayPlanningRepositoryProvider)),
);

final Provider<bool> isEndOfDayTimePassedProvider = Provider<bool>((Ref ref) {
  final String? hourStr = ref.watch(appSettingValueProvider(AppSettingsKeys.endOfDayHour)).value;
  final String? minStr = ref.watch(appSettingValueProvider(AppSettingsKeys.endOfDayMinute)).value;
  final int hour = int.tryParse(hourStr ?? '') ?? 21;
  final int min = int.tryParse(minStr ?? '') ?? 0;

  final DateTime now = DateTime.now();
  if (now.hour > hour) {
    return true;
  }
  if (now.hour == hour && now.minute >= min) {
    return true;
  }
  return false;
});
