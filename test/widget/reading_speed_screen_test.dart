import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/reading_speed_settings_screen.dart';

void main() {
  testWidgets('tapping a named reading speed card updates the setting', (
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
        home: ReadingSpeedSettingsScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Constante'), findsOneWidget);

    final constant = find.byKey(const ValueKey('reading-speed-40'));
    await tester.ensureVisible(constant);
    await tester.pumpAndSettle();
    await tester.tap(constant);
    await tester.pumpAndSettle();

    expect(repository.settings.readingSpeedPagesPerHour, 40);
  });
}
