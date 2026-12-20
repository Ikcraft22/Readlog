import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/calendar_settings_screen.dart';

void main() {
  testWidgets('calendar settings screen applies timeline mode and first day', (
    tester,
  ) async {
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
        home: CalendarSettingsScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    final emptyBooksChip = find.byKey(
      const ValueKey('calendar-timeline-mode-emptyBooksOnly'),
    );
    await tester.ensureVisible(emptyBooksChip);
    await tester.pumpAndSettle();
    await tester.tap(emptyBooksChip);
    await tester.pumpAndSettle();
    expect(
      repository.settings.calendarTimelineLines,
      CalendarTimelineLines.emptyBooksOnly,
    );

    final sundayChip = find.byKey(const ValueKey('calendar-first-day-7'));
    await tester.ensureVisible(sundayChip);
    await tester.pumpAndSettle();
    await tester.tap(sundayChip);
    await tester.pumpAndSettle();
    expect(repository.settings.calendarFirstDayOfWeek, DateTime.sunday);
  });
}
