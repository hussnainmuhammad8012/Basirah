/// Holds in-progress onboarding choices and persists them on completion.
///
/// Data captured matches plan section 7.2: app lock preference, haptics
/// preference, backup reminder preference, and end-of-day time. Onboarding
/// intentionally stays short; every value here can be changed later from
/// Settings.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_settings_keys.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/providers/core_providers.dart';

class OnboardingData {
  const OnboardingData({
    this.appLockEnabled = false,
    this.hapticsEnabled = true,
    this.backupReminderEnabled = true,
    this.endOfDayTime = const TimeOfDay(hour: 21, minute: 0),
  });

  final bool appLockEnabled;
  final bool hapticsEnabled;
  final bool backupReminderEnabled;
  final TimeOfDay endOfDayTime;

  OnboardingData copyWith({
    bool? appLockEnabled,
    bool? hapticsEnabled,
    bool? backupReminderEnabled,
    TimeOfDay? endOfDayTime,
  }) {
    return OnboardingData(
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      backupReminderEnabled: backupReminderEnabled ?? this.backupReminderEnabled,
      endOfDayTime: endOfDayTime ?? this.endOfDayTime,
    );
  }
}

class OnboardingController extends StateNotifier<OnboardingData> {
  OnboardingController(this._ref) : super(const OnboardingData());

  final Ref _ref;

  void setAppLockEnabled(bool value) => state = state.copyWith(appLockEnabled: value);

  void setHapticsEnabled(bool value) => state = state.copyWith(hapticsEnabled: value);

  void setBackupReminderEnabled(bool value) =>
      state = state.copyWith(backupReminderEnabled: value);

  void setEndOfDayTime(TimeOfDay value) => state = state.copyWith(endOfDayTime: value);

  Future<void> completeOnboarding() async {
    final appSettingsDao = _ref.read(appSettingsDaoProvider);
    final appLockService = _ref.read(appLockServiceProvider);

    await appSettingsDao.setValue(AppSettingsKeys.onboardingCompleted, 'true');
    await appSettingsDao.setValue(AppSettingsKeys.hapticsEnabled, state.hapticsEnabled.toString());
    await appSettingsDao.setValue(
      AppSettingsKeys.backupReminderEnabled,
      state.backupReminderEnabled.toString(),
    );
    await appSettingsDao.setValue(
      AppSettingsKeys.endOfDayHour,
      state.endOfDayTime.hour.toString(),
    );
    await appSettingsDao.setValue(
      AppSettingsKeys.endOfDayMinute,
      state.endOfDayTime.minute.toString(),
    );
    await appLockService.setAppLockEnabled(state.appLockEnabled);

    // The end-of-day reminder is independent of the backup-reminder
    // preference (plan section 7.14 lists them as separate settings
    // groups). Scheduling is best-effort and must never block onboarding.
    final NotificationService notificationService = _ref.read(notificationServiceProvider);
    await notificationService.requestPermission();
    await notificationService.scheduleEndOfDayReminder(
      hour: state.endOfDayTime.hour,
      minute: state.endOfDayTime.minute,
    );
  }
}

final StateNotifierProvider<OnboardingController, OnboardingData> onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingData>(
  (Ref ref) => OnboardingController(ref),
);
