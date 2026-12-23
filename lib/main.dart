import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/repositories/readlog_repository.dart';
import 'data/services/home_widget_service.dart';
import 'data/services/reading_reminder_service.dart';
import 'l10n/generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final repository = ReadlogRepository(database: database);
  await repository.initialize();

  if (Platform.isAndroid) {
    HomeWidgetService.start(repository);
    final reminderService = ReadingReminderService.instance;
    // Un fallo de notificaciones no debe impedir abrir la app.
    await reminderService.initialize().catchError(
      (Object error) => debugPrint('Recordatorios: $error'),
    );

    Future<void> synchronizeReminders() async {
      final settings = repository.settings;
      final localizations = await AppLocalizations.delegate.load(
        Locale(settings.localeCode),
      );
      await reminderService.synchronize(
        settings,
        title: localizations.readingReminderNotificationTitle,
        body: localizations.readingReminderNotificationBody,
      );
    }

    Future<void> synchronizeMonthlySummary() async {
      final settings = repository.settings;
      final localizations = await AppLocalizations.delegate.load(
        Locale(settings.localeCode),
      );
      await reminderService.synchronizeMonthly(
        enabled: settings.monthlySummaryNotification,
        title: localizations.monthlySummaryNotificationTitle,
        body: localizations.monthlySummaryNotificationBody,
        hasActivityThisMonth: ReminderSchedulePlanner.hasActivityInMonth(
          repository.sessions,
          DateTime.now(),
        ),
      );
    }

    String monthlyConfiguration() {
      final now = DateTime.now();
      final activo = ReminderSchedulePlanner.hasActivityInMonth(
        repository.sessions,
        now,
      );
      return '${repository.settings.monthlySummaryNotification}|$activo|${now.year}-${now.month}';
    }

    unawaited(
      synchronizeReminders().catchError(
        (Object error) => debugPrint('Recordatorios: $error'),
      ),
    );
    var reminderConfiguration = ReminderSchedulePlanner.configurationKey(
      repository.settings,
    );
    var monthlyKey = monthlyConfiguration();
    unawaited(
      synchronizeMonthlySummary().catchError(
        (Object error) => debugPrint('Resumen mensual: $error'),
      ),
    );
    repository.addListener(() {
      final nextConfiguration = ReminderSchedulePlanner.configurationKey(
        repository.settings,
      );
      if (nextConfiguration != reminderConfiguration) {
        reminderConfiguration = nextConfiguration;
        unawaited(synchronizeReminders());
      }
      final nextMonthly = monthlyConfiguration();
      if (nextMonthly != monthlyKey) {
        monthlyKey = nextMonthly;
        unawaited(synchronizeMonthlySummary());
      }
    });
  }

  runApp(ReadlogApp(repository: repository));
}
