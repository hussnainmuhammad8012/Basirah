/// Centralizes route paths and names.
///
/// Keeping route strings here (instead of scattered through the app) means
/// `go_router` could be replaced later with less rework, per the fallback
/// strategy in plan section 4.15.
library;

abstract final class RouteNames {
  static const String onboarding = '/onboarding';
  static const String lock = '/lock';
  static const String home = '/home';

  static const String goals = '/goals';
  static const String goalDetail = '/goals/:goalId';
  static const String createGoal = '/goals/new';
  static const String editGoal = '/goals/:goalId/edit';

  static const String requirementDetail = '/requirements/:requirementId';
  static const String createRequirement = '/goals/:goalId/requirements/new';
  static const String editRequirement = '/requirements/:requirementId/edit';

  static const String dayStart = '/day/start';
  static const String dayDetail = '/day/:dayId';

  static const String urgeTimer = '/urge-timer';

  static const String cravingLogs = '/logs/cravings';
  static const String procrastinationLogs = '/logs/procrastination';

  static const String metrics = '/metrics';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String backup = '/backup';

  static String goalDetailPath(String goalId) => '/goals/$goalId';
  static String editGoalPath(String goalId) => '/goals/$goalId/edit';
  static String createRequirementPath(String goalId) =>
      '/goals/$goalId/requirements/new';
  static String requirementDetailPath(String requirementId) =>
      '/requirements/$requirementId';
  static String editRequirementPath(String requirementId, {String? goalId}) => goalId == null
      ? '/requirements/$requirementId/edit'
      : '/requirements/$requirementId/edit?goalId=$goalId';
}
