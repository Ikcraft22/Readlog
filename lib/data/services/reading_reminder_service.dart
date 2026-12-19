import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../domain/models/goal_and_profile.dart';
import '../../domain/models/reading_activity.dart';

class ReminderOccurrence {
  const ReminderOccurrence({
    required this.dayOfWeek,
    required this.notificationId,
    required this.scheduledDate,
  });

  final int dayOfWeek;
  final int notificationId;
  final timezone.TZDateTime scheduledDate;
}

class ReminderSchedulePlanner {
  ReminderSchedulePlanner._();

  static const int notificationIdBase = 7200;
  static const int monthlySummaryId = 7299;

  static String configurationKey(AppSettings settings) => [
    settings.remindersEnabled,
    settings.reminderHour,
    settings.reminderMinute,
    ...(settings.reminderDays.toSet().toList()..sort()),
  ].join(':');

  static List<ReminderOccurrence> plan({
    required bool enabled,
    required List<int> days,
    required int hour,
    required int minute,
    required timezone.TZDateTime now,
  }) {
    if (!enabled) return const [];
    if (hour < 0 || hour > 23) {
      throw RangeError.range(hour, 0, 23, 'hour');
    }
    if (minute < 0 || minute > 59) {
      throw RangeError.range(minute, 0, 59, 'minute');
    }

    final sortedDays =
        days.where((day) => day >= 1 && day <= 7).toSet().toList()..sort();
    return sortedDays.map((day) {
      final daysAhead = (day - now.weekday + 7) % 7;
      var scheduledDate = timezone.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + daysAhead,
        hour,
        minute,
      );
      if (!scheduledDate.isAfter(now)) {
        scheduledDate = timezone.TZDateTime(
          now.location,
          now.year,
          now.month,
          now.day + daysAhead + 7,
          hour,
          minute,
        );
      }
      return ReminderOccurrence(
        dayOfWeek: day,
        notificationId: notificationIdBase + day,
        scheduledDate: scheduledDate,
      );
    }).toList();
  }

  /// Hay al menos una sesión activa que empezó en el mes de [now].
  static bool hasActivityInMonth(
    Iterable<ReadingSession> sessions,
    DateTime now,
  ) {
    return sessions.any(
      (session) =>
          session.deletedAt == null &&
          session.startedAt.year == now.year &&
          session.startedAt.month == now.month,
    );
  }

  static ReminderOccurrence? planMonthly({
    required bool enabled,
    required timezone.TZDateTime now,
  }) {
    if (!enabled) return null;

    // Día 1 del siguiente mes a las 9:00
    var scheduledDate = timezone.TZDateTime(
      now.location,
      now.year,
      now.month + 1,
      1,
      9,
      0,
    );
    // Si estamos en diciembre, avanzar al año siguiente
    if (now.month == 12) {
      scheduledDate = timezone.TZDateTime(
        now.location,
        now.year + 1,
        1,
        1,
        9,
        0,
      );
    }

    return ReminderOccurrence(
      dayOfWeek: 1,
      notificationId: monthlySummaryId,
      scheduledDate: scheduledDate,
    );
  }
}

abstract interface class ReadingReminderScheduler {
  Future<bool> requestPermission();

  Future<void> synchronize(
    AppSettings settings, {
    required String title,
    required String body,
  });

  Future<void> synchronizeMonthly({
    required bool enabled,
    required String title,
    required String body,
    required bool hasActivityThisMonth,
  });
}

class ReadingReminderService implements ReadingReminderScheduler {
  ReadingReminderService._();

  static final ReadingReminderService instance = ReadingReminderService._();

  static const _channelId = 'readlog_reading_reminders';
  static const _channelName = 'Recordatorios de lectura';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  String? _lastConfiguration;

  Future<void> initialize() async {
    if (_initialized) return;
    timezone_data.initializeTimeZones();
    final deviceTimezone = await FlutterTimezone.getLocalTimezone();
    timezone.setLocalLocation(timezone.getLocation(deviceTimezone.identifier));
    final initialized = await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_readlog_notification'),
      ),
    );
    if (initialized != true) {
      throw StateError('No se pudo inicializar el servicio de recordatorios.');
    }
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    final androidNotifications = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidNotifications?.requestNotificationsPermission() ??
        false;
  }

  @override
  Future<void> synchronize(
    AppSettings settings, {
    required String title,
    required String body,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    await initialize();

    final configuration = ReminderSchedulePlanner.configurationKey(settings);
    if (_lastConfiguration == configuration) return;

    for (var day = 1; day <= 7; day++) {
      await _notifications.cancel(
        id: ReminderSchedulePlanner.notificationIdBase + day,
      );
    }

    if (settings.remindersEnabled) {
      final occurrences = ReminderSchedulePlanner.plan(
        enabled: true,
        days: settings.reminderDays,
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
        now: timezone.TZDateTime.now(timezone.local),
      );
      const notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Avisos para continuar tu lectura.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );
      for (final occurrence in occurrences) {
        await _notifications.zonedSchedule(
          id: occurrence.notificationId,
          title: title,
          body: body,
          scheduledDate: occurrence.scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
    _lastConfiguration = configuration;
  }

  @override
  Future<void> synchronizeMonthly({
    required bool enabled,
    required String title,
    required String body,
    required bool hasActivityThisMonth,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    await initialize();

    // Cancelar notificación mensual existente
    await _notifications.cancel(
      id: ReminderSchedulePlanner.monthlySummaryId,
    );

    // Solo programar si está habilitado y hubo actividad este mes
    if (enabled && hasActivityThisMonth) {
      final occurrence = ReminderSchedulePlanner.planMonthly(
        enabled: true,
        now: timezone.TZDateTime.now(timezone.local),
      );
      if (occurrence != null) {
        const notificationDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: 'Avisos para continuar tu lectura.',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        );
        await _notifications.zonedSchedule(
          id: occurrence.notificationId,
          title: title,
          body: body,
          scheduledDate: occurrence.scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
        );
      }
    }
  }
}
