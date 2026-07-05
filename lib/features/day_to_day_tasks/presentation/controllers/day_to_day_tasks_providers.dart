import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/day_to_day_tasks_repository_impl.dart';
import '../../domain/entities/day_to_day_task.dart';
import '../../domain/entities/day_to_day_task_assignment.dart';
import '../../domain/repositories/day_to_day_tasks_repository.dart';
import '../../domain/usecases/create_day_to_day_task_usecase.dart';
import '../../domain/usecases/toggle_day_to_day_task_active_usecase.dart';
import '../../domain/usecases/update_day_to_day_task_assignment_usecase.dart';
import '../../domain/usecases/update_day_to_day_task_usecase.dart';

final Provider<DayToDayTasksRepository> dayToDayTasksRepositoryProvider =
    Provider<DayToDayTasksRepository>((Ref ref) {
  return DayToDayTasksRepositoryImpl(ref.watch(dayToDayTasksDaoProvider));
});

final Provider<CreateDayToDayTaskUseCase> createDayToDayTaskUseCaseProvider =
    Provider<CreateDayToDayTaskUseCase>((Ref ref) {
  return CreateDayToDayTaskUseCase(ref.watch(dayToDayTasksRepositoryProvider));
});

final Provider<UpdateDayToDayTaskUseCase> updateDayToDayTaskUseCaseProvider =
    Provider<UpdateDayToDayTaskUseCase>((Ref ref) {
  return UpdateDayToDayTaskUseCase(ref.watch(dayToDayTasksRepositoryProvider));
});

final Provider<ToggleDayToDayTaskActiveUseCase> toggleDayToDayTaskActiveUseCaseProvider =
    Provider<ToggleDayToDayTaskActiveUseCase>((Ref ref) {
  return ToggleDayToDayTaskActiveUseCase(ref.watch(dayToDayTasksRepositoryProvider));
});

final Provider<UpdateDayToDayTaskAssignmentUseCase>
    updateDayToDayTaskAssignmentUseCaseProvider =
        Provider<UpdateDayToDayTaskAssignmentUseCase>((Ref ref) {
  return UpdateDayToDayTaskAssignmentUseCase(ref.watch(dayToDayTasksRepositoryProvider));
});

final StreamProvider<List<DayToDayTask>> allDayToDayTasksProvider =
    StreamProvider<List<DayToDayTask>>((Ref ref) {
  return ref.watch(dayToDayTasksRepositoryProvider).watchAllTasks();
});

final StreamProvider<List<DayToDayTask>> activeDayToDayTasksProvider =
    StreamProvider<List<DayToDayTask>>((Ref ref) {
  return ref.watch(dayToDayTasksRepositoryProvider).watchActiveTasks();
});

final StreamProviderFamily<List<DayToDayTaskAssignment>, String>
    dayToDayTaskAssignmentsProvider =
        StreamProvider.family<List<DayToDayTaskAssignment>, String>((Ref ref, String dayPlanId) {
  return ref.watch(dayToDayTasksRepositoryProvider).watchAssignmentsForDay(dayPlanId);
});
