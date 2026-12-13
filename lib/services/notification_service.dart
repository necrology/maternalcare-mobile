// Local notification service for patient reminders (blood pressure, Fe tablet).
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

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
    return await android.requestNotificationsPermission() ?? false;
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
      'maternalcare_reminders',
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
}
