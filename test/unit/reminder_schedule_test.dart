import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import 'package:readlog/data/services/reading_reminder_service.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/models/reading_activity.dart';

void main() {
  setUpAll(timezone_data.initializeTimeZones);

  test('plans unique enabled weekdays at the next local time', () {
    final location = timezone.getLocation('America/Los_Angeles');
    final now = timezone.TZDateTime(location, 2026, 12, 11, 21);
    final occurrences = ReminderSchedulePlanner.plan(
      enabled: true,
      days: [DateTime.friday, DateTime.sunday, DateTime.tuesday, 5, 0, 8],
      hour: 20,
      minute: 30,
      now: now,
    );

    expect(occurrences.map((entry) => entry.dayOfWeek), [2, 5, 7]);
    expect(occurrences.map((entry) => entry.notificationId), [
      7202,
      7205,
      7207,
    ]);
    expect(
      occurrences[0].scheduledDate,
      timezone.TZDateTime(location, 2026, 12, 15, 20, 30),
    );
    expect(
      occurrences[1].scheduledDate,
      timezone.TZDateTime(location, 2026, 12, 18, 20, 30),
    );
    expect(
      occurrences[2].scheduledDate,
      timezone.TZDateTime(location, 2026, 12, 13, 20, 30),
    );
  });

  test('disabled reminders do not create schedules', () {
    final location = timezone.getLocation('Etc/UTC');
    expect(
      ReminderSchedulePlanner.plan(
        enabled: false,
        days: const [DateTime.monday],
        hour: 20,
        minute: 30,
        now: timezone.TZDateTime(location, 2026, 12, 11),
      ),
      isEmpty,
    );
  });

  test('reminder days survive settings JSON serialization', () {
    final settings = const AppSettings(
      remindersEnabled: true,
      reminderHour: 7,
      reminderMinute: 15,
      reminderDays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.remindersEnabled, isTrue);
    expect(restored.reminderHour, 7);
    expect(restored.reminderMinute, 15);
    expect(restored.reminderDays, [1, 3, 5]);
  });

  test('detects activity only in the current month and ignores deleted sessions', () {
    ReadingSession sesion(DateTime inicio, {DateTime? borrado}) => ReadingSession(
          id: 's-${inicio.toIso8601String()}',
          bookId: 'b1',
          startedAt: inicio,
          durationMinutes: 10,
          pagesRead: 5,
          updatedAt: inicio,
          deletedAt: borrado,
        );
    final ahora = DateTime(2026, 12, 19, 9);

    expect(
      ReminderSchedulePlanner.hasActivityInMonth(
        [sesion(DateTime(2026, 11, 30, 23))],
        ahora,
      ),
      isFalse,
    );
    expect(
      ReminderSchedulePlanner.hasActivityInMonth(
        [sesion(DateTime(2026, 12, 1, 8))],
        ahora,
      ),
      isTrue,
    );
    expect(
      ReminderSchedulePlanner.hasActivityInMonth(
        [sesion(DateTime(2026, 12, 3), borrado: DateTime(2026, 12, 4))],
        ahora,
      ),
      isFalse,
    );
  });
}
