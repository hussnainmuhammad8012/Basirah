/// Holds in-progress onboarding choices and persists them on completion.
///
/// Data captured matches plan section 7.2: app lock preference, haptics
/// preference, backup reminder preference, and end-of-day time. Onboarding
/// intentionally stays short; every value here can be changed later from
/// Settings.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  static const String onboardingCompletedKey = 'basirah_onboarding_completed';
  static const String hapticsEnabledKey = 'basirah_haptics_enabled';
  static const String backupReminderEnabledKey = 'basirah_backup_reminder_enabled';
  static const String endOfDayHourKey = 'basirah_end_of_day_hour';
  static const String endOfDayMinuteKey = 'basirah_end_of_day_minute';

  void setAppLockEnabled(bool value) => state = state.copyWith(appLockEnabled: value);

  void setHapticsEnabled(bool value) => state = state.copyWith(hapticsEnabled: value);

  void setBackupReminderEnabled(bool value) =>
      state = state.copyWith(backupReminderEnabled: value);

  void setEndOfDayTime(TimeOfDay value) => state = state.copyWith(endOfDayTime: value);

  Future<void> completeOnboarding() async {
    final appSettingsDao = _ref.read(appSettingsDaoProvider);
    final appLockService = _ref.read(appLockServiceProvider);

    await appSettingsDao.setValue(onboardingCompletedKey, 'true');
    await appSettingsDao.setValue(hapticsEnabledKey, state.hapticsEnabled.toString());
    await appSettingsDao.setValue(
      backupReminderEnabledKey,
      state.backupReminderEnabled.toString(),
    );
    await appSettingsDao.setValue(endOfDayHourKey, state.endOfDayTime.hour.toString());
    await appSettingsDao.setValue(endOfDayMinuteKey, state.endOfDayTime.minute.toString());
    await appLockService.setAppLockEnabled(state.appLockEnabled);
  }
}

final StateNotifierProvider<OnboardingController, OnboardingData> onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingData>(
  (Ref ref) => OnboardingController(ref),
);
