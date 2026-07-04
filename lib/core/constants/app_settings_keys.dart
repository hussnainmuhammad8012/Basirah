/// Centralizes `app_settings` key-value table keys.
///
/// Keeping every key name in one place avoids typos/duplication across
/// features that both read and write the same setting (e.g. `main.dart`
/// reads the end-of-day time that the onboarding flow wrote). Treat these
/// as stable strings once released, per the enum-stability rules in plan
/// section 8.2 — add new keys, do not rename existing ones.
library;

abstract final class AppSettingsKeys {
  static const String onboardingCompleted = 'basirah_onboarding_completed';
  static const String hapticsEnabled = 'basirah_haptics_enabled';
  static const String backupReminderEnabled = 'basirah_backup_reminder_enabled';
  static const String endOfDayHour = 'basirah_end_of_day_hour';
  static const String endOfDayMinute = 'basirah_end_of_day_minute';
}
