/// Notification service stub for appointment reminders
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: darwinSettings),
      onDidReceiveNotificationResponse: _onNotificationSelected,
    );
  }

  void _onNotificationSelected(NotificationResponse response) {
    print('Notification tapped: ${response.id}');
  }

  /// Show immediate local notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'maternalcare_reminders',
      'Pengingat MaternalCare',
      channelDescription: 'Notifikasi kunjungan ANC dan pengingat jadwal',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(id, title, body, details, payload: payload);
  }

  /// Schedule daily notification at specific hour
  /// Note: Zoned scheduling requires timezone package — falls back to immediate show
  Future<void> scheduleDaily(int id, String title, String body, {int hour = 9, int minute = 0}) async {
    try {
      // For now, show immediately — production code would integrate with flutter_timezone_plus
      // and use TZDateTime for accurate time zone-aware scheduling
      await showNotification(id: id, title: title, body: body);
    } catch (e) {
      print('Schedule failed: $e');
    }
  }
}
