import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/reading_reminder_service.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/app.dart';

void main() {
  testWidgets('Android reminder settings request permission and choose days', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });

    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    final reminderScheduler = _FakeReminderScheduler();
    await repository.reloadAll();
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          repository: repository,
          reminderScheduler: reminderScheduler,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('settings-search')),
      'recordatorios',
    );
    await tester.pumpAndSettle();

    final enabledSwitch = find.byKey(
      const ValueKey('reading-reminders-enabled'),
    );
    await tester.ensureVisible(enabledSwitch);
    await tester.tap(enabledSwitch);
    await tester.pumpAndSettle();
    expect(reminderScheduler.permissionRequests, 1);
    expect(repository.settings.remindersEnabled, isFalse);
    expect(
      find.text('Permite las notificaciones para activar los recordatorios.'),
      findsOneWidget,
    );

    reminderScheduler.permissionGranted = true;
    await tester.tap(enabledSwitch);
    await tester.pumpAndSettle();
    expect(repository.settings.remindersEnabled, isTrue);

    // G1: tras activar se avisa de la optimización de batería.
    expect(find.text('Optimización de batería'), findsOneWidget);
    expect(find.text('Abrir ajustes'), findsOneWidget);
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();
    expect(find.text('Optimización de batería'), findsNothing);

    final monday = find.byKey(const ValueKey('reading-reminder-day-1'));
    await tester.ensureVisible(monday);
    expect(tester.widget<FilterChip>(monday).selected, isTrue);
    await tester.tap(monday);
    await tester.pumpAndSettle();
    expect(repository.settings.reminderDays, isNot(contains(DateTime.monday)));
    expect(repository.settings.remindersEnabled, isTrue);

    final timeControl = find.byKey(const ValueKey('reading-reminder-time'));
    await tester.ensureVisible(timeControl);
    await tester.tap(timeControl);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });
}

class _FakeReminderScheduler implements ReadingReminderScheduler {
  bool permissionGranted = false;
  int permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> synchronize(
    AppSettings settings, {
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> synchronizeMonthly({
    required bool enabled,
    required String title,
    required String body,
    required bool hasActivityThisMonth,
  }) async {}
}
