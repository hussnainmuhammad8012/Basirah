/// Wraps `flutter_local_notifications` + `timezone` behind an app-owned
/// service, per the package abstraction rule (plan section 4.15).
///
/// Basirah only ever schedules one notification: the optional, daily,
/// user-controlled end-of-day review reminder (plan sections 4.6 and
/// 7.6, "Next-day reminder" / "End-of-day flow"). No other notifications
/// are sent, and the app must work correctly with notifications disabled
/// entirely.
///
/// Known limitation: local timezone is approximated from the device's
/// current UTC offset (`Etc/GMT±N`) rather than a real IANA timezone
/// database lookup, to avoid adding a timezone-detection dependency for a
/// single daily reminder. This means the reminder time will not
/// automatically shift across a daylight-saving transition; acceptable for
/// a best-effort personal reminder, but documented here for future
/// improvement (see docs/local/module_docs/day_planning.md).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int endOfDayReminderId = 1001;
  static const String _endOfDayChannelId = 'basirah_end_of_day';
  static const String _endOfDayChannelName = 'End-of-day review';

  static const int backupReminderId = 1002;
  static const String _backupChannelId = 'basirah_backup_reminder';
  static const String _backupChannelName = 'Backup reminder';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    _setLocalLocationFromDeviceOffset();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (error) {
      // Notifications are a convenience feature; the app must keep working
      // even if initialization fails on a given device.
      debugPrint('NotificationService: initialization failed: $error');
    }
  }

  Future<bool> requestPermission() async {
    try {
      final bool? androidGranted = await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      final bool? iosGranted = await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return (androidGranted ?? true) && (iosGranted ?? true);
    } catch (error) {
      debugPrint('NotificationService: permission request failed: $error');
      return false;
    }
  }

  /// Schedules (or reschedules) the daily end-of-day review reminder at
  /// the given local [hour]:[minute]. Uses an inexact trigger
  /// (`AndroidScheduleMode.inexactAllowWhileIdle`) so the app does not need
  /// the Android 12+ "exact alarm" permission for a reminder that does not
  /// need to-the-minute precision.
  Future<void> scheduleEndOfDayReminder({required int hour, required int minute}) async {
    if (!_initialized) {
      await initialize();
    }

    await cancelEndOfDayReminder();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _endOfDayChannelId,
      _endOfDayChannelName,
      channelDescription: 'A gentle daily reminder to review your day in Basirah.',
      importance: Importance.low,
      priority: Priority.low,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        endOfDayReminderId,
        'Time to review your day',
        'A few minutes of reflection helps patterns become visible.',
        _nextInstanceOfLocalTime(hour, minute),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error) {
      debugPrint('NotificationService: scheduling failed: $error');
    }
  }

  Future<void> cancelEndOfDayReminder() async {
    await _plugin.cancel(endOfDayReminderId);
  }

  /// Schedules (or reschedules) a one-off "time for a backup" reminder at
  /// the given absolute local [at] time (plan section 7.13, "Implement
  /// scheduled backup reminder"). Re-armed on every app startup and after
  /// every successful backup with a new [at], since this is a single
  /// reminder rather than a recurring OS-level schedule (local
  /// notification plugins do not support arbitrary "every N days"
  /// intervals out of the box).
  Future<void> scheduleBackupReminder({required DateTime at}) async {
    if (!_initialized) {
      await initialize();
    }

    await cancelBackupReminder();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _backupChannelId,
      _backupChannelName,
      channelDescription: 'A reminder to create a fresh encrypted backup of your Basirah data.',
      importance: Importance.low,
      priority: Priority.low,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        backupReminderId,
        'Back up your data',
        'It has been a while since your last encrypted backup of Basirah.',
        tz.TZDateTime.from(at, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (error) {
      debugPrint('NotificationService: backup reminder scheduling failed: $error');
    }
  }

  Future<void> cancelBackupReminder() async {
    await _plugin.cancel(backupReminderId);
  }

  tz.TZDateTime _nextInstanceOfLocalTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  void _setLocalLocationFromDeviceOffset() {
    final Duration offset = DateTime.now().timeZoneOffset;
    final int totalMinutes = offset.inMinutes;
    final String sign = totalMinutes >= 0 ? '-' : '+';
    final int absHours = totalMinutes.abs() ~/ 60;
    try {
      tz.setLocalLocation(tz.getLocation('Etc/GMT$sign$absHours'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }
}
