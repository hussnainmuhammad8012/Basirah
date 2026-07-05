/// Centralizes route paths and names.
///
/// Keeping route strings here (instead of scattered through the app) means
/// `go_router` could be replaced later with less rework, per the fallback
/// strategy in plan section 4.15.
library;

abstract final class RouteNames {
  static const String splash = '/';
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
  static const String dayEndOfDayReview = '/day/:dayId/end-of-day';

  static const String urgeTimer = '/urge-timer';
  static const String groundingNotes = '/urge-timer/notes';

  static const String cravingLogs = '/logs/cravings';
  static const String cravingCycles = '/logs/cravings/cycles';
  static const String cravingCycleDetail = '/logs/cravings/cycles/:cycleId';
  static const String logCravingEvent = '/logs/cravings/log';

  static const String procrastinationLogs = '/logs/procrastination';
  static const String procrastinationCycles = '/logs/procrastination/cycles';
  static const String procrastinationCycleDetail = '/logs/procrastination/cycles/:cycleId';
  static const String logProcrastinationEvent = '/logs/procrastination/log';

  static const String cycleGroups = '/cycle-groups';

  static const String metrics = '/metrics';
  static const String reports = '/reports';
  static const String dayToDayTasks = '/settings/day-to-day-tasks';
  static const String createDayToDayTask = '/settings/day-to-day-tasks/new';
  static const String editDayToDayTask = '/settings/day-to-day-tasks/:taskId/edit';

  static const String settings = '/settings';
  static const String pinSetup = '/settings/pin';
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

  static String dayDetailPath(String dayId) => '/day/$dayId';
  static String dayEndOfDayReviewPath(String dayId) => '/day/$dayId/end-of-day';
  static String editDayToDayTaskPath(String taskId) => '/settings/day-to-day-tasks/$taskId/edit';

  static String cravingCycleDetailPath(String cycleId) => '/logs/cravings/cycles/$cycleId';

  static String logCravingEventPath({
    String? catalogId,
    String? cycleId,
    String? timerSessionId,
    int? intensity,
    String? outcome,
  }) {
    final Map<String, String> query = <String, String>{
      'catalogId': ?catalogId,
      'cycleId': ?cycleId,
      'timerSessionId': ?timerSessionId,
      'intensity': ?intensity?.toString(),
      'outcome': ?outcome,
    };
    if (query.isEmpty) {
      return logCravingEvent;
    }
    return Uri(path: logCravingEvent, queryParameters: query).toString();
  }

  static String procrastinationCycleDetailPath(String cycleId) =>
      '/logs/procrastination/cycles/$cycleId';

  static String logProcrastinationEventPath({
    String? catalogId,
    String? cycleId,
    String? goalId,
    String? requirementId,
    String? timerSessionId,
  }) {
    final Map<String, String> query = <String, String>{
      'catalogId': ?catalogId,
      'cycleId': ?cycleId,
      'goalId': ?goalId,
      'requirementId': ?requirementId,
      'timerSessionId': ?timerSessionId,
    };
    if (query.isEmpty) {
      return logProcrastinationEvent;
    }
    return Uri(path: logProcrastinationEvent, queryParameters: query).toString();
  }
}
