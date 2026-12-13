import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/theme/readlog_theme.dart';
import 'package:readlog/app.dart';

void main() {
  testWidgets(
    'settings search filters sections and exposes complete controls',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final database = AppDatabase(NativeDatabase.memory());
      final repository = ReadlogRepository(database: database);
      await repository.reloadAll();
      addTearDown(() async {
        repository.dispose();
        await tester.runAsync(database.close);
      });

      await tester.pumpWidget(_settingsApp(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('settings-search')),
        'fondos',
      );
      await tester.pumpAndSettle();
      expect(find.text('Fondos'), findsOneWidget);
      expect(find.text('Exportar biblioteca'), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('background-pattern')),
      );
      await tester.tap(find.byKey(const ValueKey('background-pattern')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Puntos').last);
      await tester.pumpAndSettle();
      expect(repository.settings.backgroundPattern, 'dots');

      await tester.enterText(
        find.byKey(const ValueKey('settings-search')),
        'tema',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('theme-color-2')));
      await tester.tap(find.byKey(const ValueKey('theme-color-2')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(repository.settings.themePreset, 'custom');
      expect(repository.settings.customColors[2], 0xFF123456);

      await tester.enterText(
        find.byKey(const ValueKey('settings-search')),
        'velocidad',
      );
      await tester.pumpAndSettle();
      final preset = find.byKey(const ValueKey('reading-speed-65'));
      await tester.ensureVisible(preset);
      await tester.tap(preset);
      await tester.pumpAndSettle();
      expect(repository.settings.readingSpeedPagesPerHour, 65);

      final slider = find.byKey(const ValueKey('reading-speed-slider'));
      await tester.ensureVisible(slider);
      await tester.drag(slider, const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(
        repository.settings.readingSpeedPagesPerHour,
        inInclusiveRange(10, 120),
      );
      expect(repository.settings.readingSpeedPagesPerHour, isNot(65));
    },
  );

  test(
    'theme, background, and reading speed persist after reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-settings-test-',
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
            themePreset: 'custom',
            isDarkMode: false,
            customColors: const [
              0xFFF8F4EC,
              0xFFFFFFFF,
              0xFF123456,
              0xFF2B241E,
            ],
            backgroundPattern: 'paper',
            readingSpeedPagesPerHour: 65,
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
        expect(reopenedRepository.settings.themePreset, 'custom');
        expect(reopenedRepository.settings.customColors[2], 0xFF123456);
        expect(reopenedRepository.settings.backgroundPattern, 'paper');
        expect(reopenedRepository.settings.readingSpeedPagesPerHour, 65);
        expect(
          ReadlogTheme.backgroundColorFor(reopenedRepository.settings),
          const Color(0xFFF8F4EC),
        );
      } finally {
        reopenedRepository.dispose();
        await reopenedDatabase.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

Widget _settingsApp(ReadlogRepository repository) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: SettingsScreen(repository: repository),
);
