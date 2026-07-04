/// Shared domain enums used by the urge timer, craving logs, and
/// procrastination logs features (plan section 9).
///
/// These live in `core/domain` rather than inside one feature because the
/// same vocabulary (outcome, cause, temperature) is shared across
/// `urge_timer_sessions`, `craving_events`, and other tables. Stable
/// string mapping happens in each feature's own mapper, next to the
/// relevant `*Values` constants in `core/database/tables/urge_tables.dart`.
library;

enum UrgeOutcome { survived, failed, grey, unknown }

enum CauseType { internal, external, mixed, unknown }

enum TemperatureType { hot, normal, cold, unknown }

enum CycleStatus { active, resolved, abandoned, unresolved }

/// Which flow the 90-second timer was ultimately used for.
enum TimerSelectedType { craving, procrastination, unspecified }

enum CycleGroupType { craving, procrastination, mixed }

enum ProcrastinationOutcome { returnedToWork, delayedButCompleted, lostSession, unresolved }
