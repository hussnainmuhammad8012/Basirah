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

  // --- Timer (plan section 7.14, "Timer") ---
  static const String timerIntervalTicksEnabled = 'basirah_timer_interval_ticks_enabled';

  // --- Day planning (plan section 7.14, "Day planning") ---
  static const String defaultDayType = 'basirah_default_day_type';
  static const String defaultMinimumWorkMinutes = 'basirah_default_minimum_work_minutes';

  // --- Backups (plan section 7.14, "Backups") ---
  static const String backupScheduleFrequencyDays = 'basirah_backup_schedule_frequency_days';
  static const String lastBackupAt = 'basirah_last_backup_at';

  // --- Appearance (plan section 7.14, "Appearance") ---
  static const String reducedMotionEnabled = 'basirah_reduced_motion_enabled';

  // --- Privacy & security (plan section 7.14, "Privacy & security") ---
  // Note: the app-lock enabled flag, PIN hash, biometric-unlock flag, and
  // auto-lock duration are security-sensitive and live in secure storage via
  // [AppLockService] instead of this key-value table. `hideAppPreview` and
  // `exportWarningEnabled` are not secrets, so they live here.
  static const String hideAppPreviewEnabled = 'basirah_hide_app_preview_enabled';
  static const String exportWarningEnabled = 'basirah_export_warning_enabled';
}
