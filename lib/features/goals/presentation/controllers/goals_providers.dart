/// Riverpod providers wiring the goals feature together: repository, use
/// cases, and reactive data for the presentation layer.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/goals_repository_impl.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goals_repository.dart';
import '../../domain/usecases/calculate_goal_progress_usecase.dart';
import '../../domain/usecases/create_goal_usecase.dart';
import '../../domain/usecases/delete_goal_usecase.dart';
import '../../domain/usecases/update_goal_usecase.dart';

final Provider<GoalsRepository> goalsRepositoryProvider = Provider<GoalsRepository>(
  (Ref ref) => GoalsRepositoryImpl(ref.watch(goalsDaoProvider)),
);

final Provider<CreateGoalUseCase> createGoalUseCaseProvider = Provider<CreateGoalUseCase>(
  (Ref ref) => CreateGoalUseCase(ref.watch(goalsRepositoryProvider)),
);

final Provider<UpdateGoalUseCase> updateGoalUseCaseProvider = Provider<UpdateGoalUseCase>(
  (Ref ref) => UpdateGoalUseCase(ref.watch(goalsRepositoryProvider)),
);

final Provider<DeleteGoalUseCase> deleteGoalUseCaseProvider = Provider<DeleteGoalUseCase>(
  (Ref ref) => DeleteGoalUseCase(ref.watch(goalsRepositoryProvider)),
);

final Provider<CalculateGoalProgressUseCase> calculateGoalProgressUseCaseProvider =
    Provider<CalculateGoalProgressUseCase>((Ref ref) => const CalculateGoalProgressUseCase());

final StreamProvider<List<Goal>> allGoalsProvider = StreamProvider<List<Goal>>(
  (Ref ref) => ref.watch(goalsRepositoryProvider).watchAllGoals(),
);

final StreamProviderFamily<Goal?, String> goalByIdProvider = StreamProvider.family<Goal?, String>(
  (Ref ref, String goalId) => ref.watch(goalsRepositoryProvider).watchGoalById(goalId),
);
