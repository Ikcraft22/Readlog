import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/repositories/readlog_repository.dart';
import 'data/services/reading_reminder_service.dart';
import 'l10n/generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final repository = ReadlogRepository(database: database);
  await repository.initialize();

  if (Platform.isAndroid) {
    final reminderService = ReadingReminderService.instance;
    await reminderService.initialize();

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

    await synchronizeReminders();
    var reminderConfiguration = ReminderSchedulePlanner.configurationKey(
      repository.settings,
    );
    var monthlyKey = monthlyConfiguration();
    await synchronizeMonthlySummary();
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
