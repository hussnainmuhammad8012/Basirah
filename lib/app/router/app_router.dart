/// Defines the Basirah navigation graph using `go_router`.
///
/// As of Phase 8, every route in the plan maps to a real screen; no
/// `ComingSoonScreen` placeholders remain.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/backup_restore/presentation/screens/backup_home_screen.dart';
import '../../features/craving_logs/presentation/screens/craving_catalog_screen.dart';
import '../../features/craving_logs/presentation/screens/craving_cycle_detail_screen.dart';
import '../../features/craving_logs/presentation/screens/craving_cycles_screen.dart';
import '../../features/craving_logs/presentation/screens/log_craving_event_screen.dart';
import '../../features/cycle_groups/presentation/screens/cycle_groups_screen.dart';
import '../../features/day_planning/presentation/screens/day_detail_screen.dart';
import '../../features/day_planning/presentation/screens/day_start_screen.dart';
import '../../features/day_planning/presentation/screens/end_of_day_review_screen.dart';
import '../../features/goals/presentation/screens/create_edit_goal_screen.dart';
import '../../features/goals/presentation/screens/goal_detail_screen.dart';
import '../../features/goals/presentation/screens/goals_list_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/metrics/presentation/screens/metrics_dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/procrastination_logs/presentation/screens/log_procrastination_event_screen.dart';
import '../../features/procrastination_logs/presentation/screens/procrastination_catalog_screen.dart';
import '../../features/procrastination_logs/presentation/screens/procrastination_cycle_detail_screen.dart';
import '../../features/procrastination_logs/presentation/screens/procrastination_cycles_screen.dart';
import '../../features/reports/presentation/screens/reports_home_screen.dart';
import '../../features/requirements/presentation/screens/create_edit_requirement_screen.dart';
import '../../features/requirements/presentation/screens/requirement_detail_screen.dart';
import '../../features/settings/presentation/screens/lock_screen.dart';
import '../../features/settings/presentation/screens/pin_setup_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/day_to_day_tasks/presentation/screens/day_to_day_tasks_list_screen.dart';
import '../../features/day_to_day_tasks/presentation/screens/create_edit_day_to_day_task_screen.dart';
import '../../features/urge_timer/presentation/screens/grounding_notes_screen.dart';
import '../../features/urge_timer/presentation/screens/urge_timer_screen.dart';
import 'route_names.dart';

GoRouter buildAppRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.splash,
        builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (BuildContext context, GoRouterState state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.lock,
        builder: (BuildContext context, GoRouterState state) => const LockScreen(),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (BuildContext context, GoRouterState state) => const HomeScreen(),
      ),
      GoRoute(
        path: RouteNames.goals,
        builder: (BuildContext context, GoRouterState state) => const GoalsListScreen(),
      ),
      GoRoute(
        path: RouteNames.createGoal,
        builder: (BuildContext context, GoRouterState state) => const CreateEditGoalScreen(),
      ),
      GoRoute(
        path: RouteNames.editGoal,
        builder: (BuildContext context, GoRouterState state) => CreateEditGoalScreen(
          goalId: state.pathParameters['goalId'],
        ),
      ),
      GoRoute(
        path: RouteNames.goalDetail,
        builder: (BuildContext context, GoRouterState state) => GoalDetailScreen(
          goalId: state.pathParameters['goalId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.createRequirement,
        builder: (BuildContext context, GoRouterState state) => CreateEditRequirementScreen(
          goalId: state.pathParameters['goalId']!,
          parentRequirementId: state.uri.queryParameters['parentRequirementId'],
        ),
      ),
      GoRoute(
        path: RouteNames.editRequirement,
        builder: (BuildContext context, GoRouterState state) => CreateEditRequirementScreen(
          goalId: state.uri.queryParameters['goalId'] ?? '',
          requirementId: state.pathParameters['requirementId'],
        ),
      ),
      GoRoute(
        path: RouteNames.requirementDetail,
        builder: (BuildContext context, GoRouterState state) => RequirementDetailScreen(
          requirementId: state.pathParameters['requirementId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.dayStart,
        builder: (BuildContext context, GoRouterState state) => const DayStartScreen(),
      ),
      GoRoute(
        path: RouteNames.dayDetail,
        builder: (BuildContext context, GoRouterState state) =>
            DayDetailScreen(dayId: state.pathParameters['dayId']!),
      ),
      GoRoute(
        path: RouteNames.dayEndOfDayReview,
        builder: (BuildContext context, GoRouterState state) =>
            EndOfDayReviewScreen(dayId: state.pathParameters['dayId']!),
      ),
      GoRoute(
        path: RouteNames.urgeTimer,
        builder: (BuildContext context, GoRouterState state) => const UrgeTimerScreen(),
      ),
      GoRoute(
        path: RouteNames.groundingNotes,
        builder: (BuildContext context, GoRouterState state) => const GroundingNotesScreen(),
      ),
      GoRoute(
        path: RouteNames.cravingLogs,
        builder: (BuildContext context, GoRouterState state) => const CravingCatalogScreen(),
      ),
      GoRoute(
        path: RouteNames.cravingCycles,
        builder: (BuildContext context, GoRouterState state) => const CravingCyclesScreen(),
      ),
      GoRoute(
        path: RouteNames.cravingCycleDetail,
        builder: (BuildContext context, GoRouterState state) =>
            CravingCycleDetailScreen(cycleId: state.pathParameters['cycleId']!),
      ),
      GoRoute(
        path: RouteNames.logCravingEvent,
        builder: (BuildContext context, GoRouterState state) => LogCravingEventScreen(
          catalogId: state.uri.queryParameters['catalogId'],
          cycleId: state.uri.queryParameters['cycleId'],
          timerSessionId: state.uri.queryParameters['timerSessionId'],
          initialIntensity: int.tryParse(state.uri.queryParameters['intensity'] ?? ''),
          initialOutcome: state.uri.queryParameters['outcome'],
        ),
      ),
      GoRoute(
        path: RouteNames.procrastinationLogs,
        builder: (BuildContext context, GoRouterState state) => const ProcrastinationCatalogScreen(),
      ),
      GoRoute(
        path: RouteNames.procrastinationCycles,
        builder: (BuildContext context, GoRouterState state) => const ProcrastinationCyclesScreen(),
      ),
      GoRoute(
        path: RouteNames.procrastinationCycleDetail,
        builder: (BuildContext context, GoRouterState state) =>
            ProcrastinationCycleDetailScreen(cycleId: state.pathParameters['cycleId']!),
      ),
      GoRoute(
        path: RouteNames.logProcrastinationEvent,
        builder: (BuildContext context, GoRouterState state) => LogProcrastinationEventScreen(
          catalogId: state.uri.queryParameters['catalogId'],
          cycleId: state.uri.queryParameters['cycleId'],
          goalId: state.uri.queryParameters['goalId'],
          requirementId: state.uri.queryParameters['requirementId'],
          timerSessionId: state.uri.queryParameters['timerSessionId'],
        ),
      ),
      GoRoute(
        path: RouteNames.cycleGroups,
        builder: (BuildContext context, GoRouterState state) => const CycleGroupsScreen(),
      ),
      GoRoute(
        path: RouteNames.metrics,
        builder: (BuildContext context, GoRouterState state) => const MetricsDashboardScreen(),
      ),
      GoRoute(
        path: RouteNames.reports,
        builder: (BuildContext context, GoRouterState state) => const ReportsHomeScreen(),
      ),
      GoRoute(
        path: RouteNames.dayToDayTasks,
        builder: (BuildContext context, GoRouterState state) => const DayToDayTasksListScreen(),
      ),
      GoRoute(
        path: RouteNames.createDayToDayTask,
        builder: (BuildContext context, GoRouterState state) => const CreateEditDayToDayTaskScreen(),
      ),
      GoRoute(
        path: RouteNames.editDayToDayTask,
        builder: (BuildContext context, GoRouterState state) => CreateEditDayToDayTaskScreen(
          taskId: state.pathParameters['taskId'],
        ),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (BuildContext context, GoRouterState state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.pinSetup,
        builder: (BuildContext context, GoRouterState state) => const PinSetupScreen(),
      ),
      GoRoute(
        path: RouteNames.backup,
        builder: (BuildContext context, GoRouterState state) => const BackupHomeScreen(),
      ),
    ],
  );
}
