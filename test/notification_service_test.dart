// Tests for the daily-reminder configuration.
//
// The scheduling itself needs the Android plugin, which is not available in a
// unit test; these tests pin down the parts that can silently go wrong:
// persisted toggle state, the reminder definitions, and the next-fire-time
// calculation that decides whether a reminder fires today or tomorrow.

import 'package:flutter_test/flutter_test.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:maternalcare/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.init();
  });

  group('DailyReminder definitions', () {
    test('reminder ids are unique', () {
      final ids = DailyReminder.all.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length,
          reason: 'duplicate ids would make one reminder cancel the other');
    });

    test('reminder storage keys are unique', () {
      final keys = DailyReminder.all.map((r) => r.key).toList();
      expect(keys.toSet().length, keys.length);
    });

    test('blood pressure reminder is 08:00 and iron tablet is 20:00', () {
      expect(DailyReminder.bloodPressureReminder.hour, 8);
      expect(DailyReminder.bloodPressureReminder.minute, 0);
      expect(DailyReminder.ironTabletReminder.hour, 20);
      expect(DailyReminder.ironTabletReminder.minute, 0);
    });

    test('timeLabel is zero-padded', () {
      expect(DailyReminder.bloodPressureReminder.timeLabel, '08:00');
      expect(DailyReminder.ironTabletReminder.timeLabel, '20:00');
    });
  });

  group('reminder persistence', () {
    test('reminders are disabled when nothing is stored', () async {
      final service = NotificationService();
      expect(await service.isEnabled(DailyReminder.bloodPressureReminder), isFalse);
      expect(await service.isEnabled(DailyReminder.ironTabletReminder), isFalse);
    });

    test('isEnabled reads the persisted flag', () async {
      await LocalStorage.setBool(DailyReminder.bloodPressureReminder.key, true);
      final service = NotificationService();
      expect(await service.isEnabled(DailyReminder.bloodPressureReminder), isTrue);
      // The other reminder must be unaffected.
      expect(await service.isEnabled(DailyReminder.ironTabletReminder), isFalse);
    });

    test('an explicit false is distinct from never set', () async {
      await LocalStorage.setBool(DailyReminder.ironTabletReminder.key, false);
      final service = NotificationService();
      expect(await service.isEnabled(DailyReminder.ironTabletReminder), isFalse);
    });
  });

  group('nextInstanceOf scheduling window', () {
    late tz.Location jakarta;

    setUpAll(() {
      tzdata.initializeTimeZones();
      jakarta = tz.getLocation('Asia/Jakarta');
    });

    // Exercise the production helper directly, so this test fails if the real
    // scheduling rule regresses rather than checking a local copy of it.
    tz.TZDateTime nextInstanceOf(
      int hour,
      int minute, {
      required tz.TZDateTime now,
    }) =>
        nextDailyInstance(hour, minute, now: now);

    test('schedules later today when the time has not passed', () {
      final now = tz.TZDateTime(jakarta, 2026, 12, 13, 6, 30);
      final next = nextInstanceOf(8, 0, now: now);
      expect(next.day, 13);
      expect(next.hour, 8);
      expect(next.minute, 0);
    });

    test('schedules tomorrow once the time has passed', () {
      final now = tz.TZDateTime(jakarta, 2026, 12, 13, 9, 15);
      final next = nextInstanceOf(8, 0, now: now);
      expect(next.day, 14);
      expect(next.hour, 8);
    });

    test('fires tomorrow when the current time equals the target', () {
      final now = tz.TZDateTime(jakarta, 2026, 12, 13, 8, 0);
      final next = nextInstanceOf(8, 0, now: now);
      expect(next.day, 14,
          reason: 'an exact match has already fired; scheduling today would '
              'immediately re-deliver the notification');
    });

    test('evening reminder is still today during the afternoon', () {
      final now = tz.TZDateTime(jakarta, 2026, 12, 13, 14, 0);
      final next = nextInstanceOf(20, 0, now: now);
      expect(next.day, 13);
      expect(next.hour, 20);
    });
  });
}
