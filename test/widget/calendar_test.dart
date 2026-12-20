import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/use_cases/calendar_layout.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/profile/profile_screen.dart';

void main() {
  test('calendar layout orders weekdays and renders adjacent dates', () {
    expect(CalendarMonthLayout.weekdays(DateTime.sunday), [
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
    ]);
    expect(CalendarMonthLayout.weekdays(0).first, DateTime.monday);

    final cells = CalendarMonthLayout.monthCells(
      year: 2024,
      month: DateTime.june,
      firstDayOfWeek: DateTime.sunday,
      showAdjacentDays: true,
    );
    expect(cells.first, DateTime(2024, 5, 26));
    expect(cells.last, DateTime(2024, 7, 6));
    expect(cells, hasLength(42));

    final monthOnly = CalendarMonthLayout.monthCells(
      year: 2024,
      month: DateTime.june,
      firstDayOfWeek: DateTime.sunday,
      showAdjacentDays: false,
    );
    expect(monthOnly.first, isNull);
    expect(monthOnly.whereType<DateTime>().first, DateTime(2024, 6, 1));
    expect(monthOnly, hasLength(36));
  });

  testWidgets('calendar exposes options and timeline lines', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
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
        home: ProfileScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    final today = DateTime.now();
    final optionsButton = find.byKey(const ValueKey('calendar-options'));
    final timelineLine = find.byKey(
      ValueKey(
        'calendar-timeline-${DateTime(today.year, today.month, today.day).toIso8601String()}',
      ),
    );
    expect(timelineLine, findsOneWidget);

    expect(tester.widget<IconButton>(optionsButton).onPressed, isNotNull);
    await tester.tap(optionsButton);
    await tester.pumpAndSettle();
    expect(find.text('Primer día de la semana'), findsOneWidget);
    expect(find.text('Mostrar días de meses adyacentes'), findsOneWidget);
    expect(find.text('Mostrar líneas de cronología'), findsOneWidget);
  });

  test('calendar settings persist after reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-calendar-test-',
    );
    final databaseFile = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    final database = AppDatabase(NativeDatabase(databaseFile));
    final repository = ReadlogRepository(database: database);
    try {
      await repository.reloadAll();
      await repository.updateSettings(
        repository.settings.copyWith(
          calendarFirstDayOfWeek: DateTime.sunday,
          calendarShowAdjacentDays: true,
          calendarTimelineLines: CalendarTimelineLines.never,
        ),
      );
    } finally {
      repository.dispose();
      await database.close();
    }

    final reopenedDatabase = AppDatabase(NativeDatabase(databaseFile));
    final reopenedRepository = ReadlogRepository(database: reopenedDatabase);
    try {
      await reopenedRepository.reloadAll();
      expect(
        reopenedRepository.settings.calendarFirstDayOfWeek,
        DateTime.sunday,
      );
      expect(reopenedRepository.settings.calendarShowAdjacentDays, isTrue);
      expect(
        reopenedRepository.settings.calendarTimelineLines,
        CalendarTimelineLines.never,
      );
    } finally {
      reopenedRepository.dispose();
      await reopenedDatabase.close();
      await directory.delete(recursive: true);
    }
  });
}
