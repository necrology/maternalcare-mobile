// Local notification service for patient reminders (blood pressure, Fe tablet).
//
// Reminders are *recurring*: enabling one schedules a daily notification at a
// fixed wall-clock time, and the enabled flag is persisted so the schedule
// survives an app restart. A one-shot `show()` would fire once and never again,
// which is why the daily path goes through `zonedSchedule`.
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Ids for the recurring reminders. Fixed so a re-schedule replaces the old one
/// instead of stacking duplicates.
class ReminderIds {
  ReminderIds._();

  static const int bloodPressure = 1;
  static const int ironTablet = 2;
}

/// A reminder that repeats every day at a wall-clock time.
class DailyReminder {
  const DailyReminder({
    required this.id,
    required this.key,
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
  });

  final int id;
  final String key;
  final int hour;
  final int minute;
  final String title;
  final String body;

  /// e.g. `08:00`
  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static const DailyReminder bloodPressureReminder = DailyReminder(
    id: ReminderIds.bloodPressure,
    key: 'reminder_bp_enabled',
    hour: 8,
    minute: 0,
    title: 'Pengingat Tekanan Darah',
    body: 'Ayo ukur tekanan darah pagi ini dan catat di MaternalCare.',
  );

  static const DailyReminder ironTabletReminder = DailyReminder(
    id: ReminderIds.ironTablet,
    key: 'reminder_fe_enabled',
    hour: 20,
    minute: 0,
    title: 'Pengingat Tablet Fe',
    body: 'Jangan lupa minum tablet tambah darah (Fe) malam ini.',
  );

  static const List<DailyReminder> all = [
    bloodPressureReminder,
    ironTabletReminder,
  ];
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _timezoneReady = false;

  static const String _channelId = 'maternalcare_reminders';

  /// Sets up the plugin and the timezone database. Safe to call repeatedly.
  Future<void> initialize() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();

    try {
      await _plugin.initialize(
        const InitializationSettings(android: androidSettings, iOS: darwinSettings),
        onDidReceiveNotificationResponse: _onNotificationSelected,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init failed: $e');
      return;
    }

    await _initTimezone();
  }

  /// `zonedSchedule` needs a real timezone, not UTC: a reminder at 08:00 in
  /// WIB must stay at 08:00 local after the device timezone changes.
  Future<void> _initTimezone() async {
    if (_timezoneReady) return;
    try {
      tzdata.initializeTimeZones();
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
      _timezoneReady = true;
    } catch (e) {
      // Fall back to UTC rather than throwing: a reminder an hour off beats no
      // reminder at all, and this keeps the settings screen usable.
      debugPrint('Timezone init failed, falling back to UTC: $e');
      try {
        tzdata.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation('UTC'));
        _timezoneReady = true;
      } catch (inner) {
        debugPrint('Timezone fallback failed: $inner');
      }
    }
  }

  void _onNotificationSelected(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.id}');
  }

  /// Requests the Android 13+ POST_NOTIFICATIONS permission.
  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission() ?? false;

    // Android 12+ refuses exact alarms unless the app may use them. Daily
    // health reminders are user-visible and time-specific, so ask; if the user
    // declines, the schedule falls back to inexact delivery.
    if (granted) {
      try {
        await android.requestExactAlarmsPermission();
      } catch (e) {
        debugPrint('Exact alarm permission unavailable: $e');
      }
    }
    return granted;
  }

  /// Shows an immediate local notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Pengingat MaternalCare',
      channelDescription: 'Notifikasi kunjungan ANC dan pengingat jadwal',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.show(id, title, body, details, payload: payload);
    } catch (e) {
      debugPrint('NotificationService show failed: $e');
    }
  }

  /// Schedules [reminder] to repeat every day at its configured time.
  Future<bool> scheduleDaily(DailyReminder reminder) async {
    await initialize();
    if (!_timezoneReady) {
      debugPrint('Cannot schedule: timezone not ready');
      return false;
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Pengingat MaternalCare',
      channelDescription: 'Notifikasi kunjungan ANC dan pengingat jadwal',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        reminder.id,
        reminder.title,
        reminder.body,
        _nextInstanceOf(reminder.hour, reminder.minute),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Repeats at the same wall-clock time every day.
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: reminder.key,
      );
      return true;
    } catch (e) {
      debugPrint('scheduleDaily failed for ${reminder.key}: $e');
      return false;
    }
  }

  /// Cancels the recurring notification for [reminder].
  Future<void> cancelDaily(DailyReminder reminder) async {
    await initialize();
    try {
      await _plugin.cancel(reminder.id);
    } catch (e) {
      debugPrint('cancelDaily failed for ${reminder.key}: $e');
    }
  }

  /// Reads whether [reminder] is enabled from disk.
  Future<bool> isEnabled(DailyReminder reminder) async {
    return await LocalStorage.getBool(reminder.key) ?? false;
  }

  /// Turns [reminder] on or off and persists the choice.
  Future<bool> setEnabled(DailyReminder reminder, bool enabled) async {
    await initialize();
    if (enabled) {
      final ok = await scheduleDaily(reminder);
      if (!ok) return false;
    } else {
      await cancelDaily(reminder);
    }
    await LocalStorage.setBool(reminder.key, enabled);
    return true;
  }

  /// Re-applies every enabled reminder. Called on app start because a device
  /// reboot or an app update can drop pending alarms.
  Future<void> restoreSchedules() async {
    await initialize();
    if (!_timezoneReady) return;
    for (final reminder in DailyReminder.all) {
      if (await isEnabled(reminder)) {
        await scheduleDaily(reminder);
      }
    }
  }

  /// The next occurrence of [hour]:[minute], today if still ahead, else tomorrow.
  tz.TZDateTime _nextInstanceOf(int hour, int minute) =>
      nextDailyInstance(hour, minute);
}

/// The next occurrence of [hour]:[minute] in the local timezone.
///
/// Today's slot is only used when it is strictly in the future: if the current
/// time already equals the target, scheduling "today" would fire a reminder
/// that has just been delivered, so the next one goes to tomorrow instead.
///
/// [now] exists so the boundary behaviour can be tested without waiting for
/// real wall-clock time.
tz.TZDateTime nextDailyInstance(int hour, int minute, {tz.TZDateTime? now}) {
  final reference = now ?? tz.TZDateTime.now(tz.local);
  var scheduled = tz.TZDateTime(
    reference.location,
    reference.year,
    reference.month,
    reference.day,
    hour,
    minute,
  );
  if (!scheduled.isAfter(reference)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}
