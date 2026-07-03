/// Defines the Basirah navigation graph using `go_router`.
///
/// Screens for modules not yet implemented use `ComingSoonScreen` so
/// navigation stays fully wired while features are built phase by phase
/// (plan Phase 1, "Add route skeletons").
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/coming_soon_screen.dart';
import '../../features/goals/presentation/screens/create_edit_goal_screen.dart';
import '../../features/goals/presentation/screens/goal_detail_screen.dart';
import '../../features/goals/presentation/screens/goals_list_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/requirements/presentation/screens/create_edit_requirement_screen.dart';
import '../../features/requirements/presentation/screens/requirement_detail_screen.dart';
import 'route_names.dart';

GoRouter buildAppRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.onboarding,
        builder: (BuildContext context, GoRouterState state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.lock,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Unlock Basirah', icon: Icons.lock_outline),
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
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Start Day', icon: Icons.today_outlined),
      ),
      GoRoute(
        path: RouteNames.dayDetail,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Day Plan', icon: Icons.today_outlined),
      ),
      GoRoute(
        path: RouteNames.urgeTimer,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: '90-Second Timer', icon: Icons.timer_outlined),
      ),
      GoRoute(
        path: RouteNames.cravingLogs,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Craving Logs', icon: Icons.bolt_outlined),
      ),
      GoRoute(
        path: RouteNames.procrastinationLogs,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Procrastination Logs', icon: Icons.hourglass_bottom_outlined),
      ),
      GoRoute(
        path: RouteNames.metrics,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Metrics & Insights', icon: Icons.insights_outlined),
      ),
      GoRoute(
        path: RouteNames.reports,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Reports', icon: Icons.description_outlined),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Settings', icon: Icons.settings_outlined),
      ),
      GoRoute(
        path: RouteNames.backup,
        builder: (BuildContext context, GoRouterState state) =>
            const ComingSoonScreen(title: 'Backup & Restore', icon: Icons.cloud_outlined),
      ),
    ],
  );
}
