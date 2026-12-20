import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import 'package:readlog/data/services/reading_reminder_service.dart';

void main() {
  setUpAll(timezone_data.initializeTimeZones);

  test('monthly summary is disabled when the setting is off', () {
    final location = timezone.getLocation('America/Bogota');
    final now = timezone.TZDateTime(location, 2026, 6, 15, 10);
    expect(
      ReminderSchedulePlanner.planMonthly(enabled: false, now: now),
      isNull,
    );
  });

  test('monthly summary is scheduled for the 1st at 09:00 of next month', () {
    final location = timezone.getLocation('America/Bogota');
    final now = timezone.TZDateTime(location, 2026, 6, 15, 10);
    final occurrence = ReminderSchedulePlanner.planMonthly(
      enabled: true,
      now: now,
    );

    expect(occurrence, isNotNull);
    expect(
      occurrence!.notificationId,
      ReminderSchedulePlanner.monthlySummaryId,
    );
    expect(
      occurrence.scheduledDate,
      timezone.TZDateTime(location, 2026, 7, 1, 9),
    );
  });

  test('monthly summary in December rolls over to January of next year', () {
    final location = timezone.getLocation('America/Bogota');
    final now = timezone.TZDateTime(location, 2026, 12, 20, 13);
    final occurrence = ReminderSchedulePlanner.planMonthly(
      enabled: true,
      now: now,
    );

    expect(
      occurrence!.scheduledDate,
      timezone.TZDateTime(location, 2027, 1, 1, 9),
    );
  });
}
