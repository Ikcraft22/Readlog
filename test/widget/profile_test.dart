import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/profile/profile_screen.dart';

void main() {
  testWidgets('profile editor exposes details and card controls', (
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
        home: ProfileScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.byType(Switch), findsNWidgets(10));

    final goalVisibility = find.byKey(
      const ValueKey('profile-card-visible-goal'),
    );
    await tester.ensureVisible(goalVisibility);
    await tester.tap(goalVisibility);
    await tester.pump();
    expect(tester.widget<Switch>(goalVisibility).value, isFalse);

    final moveStatsDown = find.byKey(
      const ValueKey('profile-card-down-quick_stats'),
    );
    await tester.ensureVisible(moveStatsDown);
    await tester.tap(moveStatsDown);
    await tester.pump();
    expect(find.byKey(const ValueKey('profile-card-goal')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('profile-card-quick_stats')),
      findsOneWidget,
    );

    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('profile-card-up-quick_stats')),
          )
          .onPressed,
      isNotNull,
    );
  });

  test('profile and card preferences persist after reopening', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'readlog-profile-test-',
    );
    final databaseFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}profile.sqlite',
    );
    final database = AppDatabase(NativeDatabase(databaseFile));
    final repository = ReadlogRepository(database: database);
    final avatarFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}avatar.png',
    );
    try {
      await repository.reloadAll();
      await avatarFile.writeAsBytes([1, 2, 3]);
      await repository.updateProfile(
        repository.profile.copyWith(
          displayName: 'Lector de prueba',
          username: '@prueba',
          bio: 'Leo a diario',
          avatarPath: avatarFile.path,
          profileCardsOrder: const [
            'goal',
            'quick_stats',
            'calendar',
            'shelves',
            'reading_now',
          ],
          hiddenProfileCards: const ['goal'],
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
      expect(reopenedRepository.profile.displayName, 'Lector de prueba');
      expect(reopenedRepository.profile.username, '@prueba');
      expect(reopenedRepository.profile.bio, 'Leo a diario');
      expect(reopenedRepository.profile.avatarPath, avatarFile.path);
      expect(reopenedRepository.profile.profileCardsOrder.take(2), [
        'goal',
        'quick_stats',
      ]);
      expect(reopenedRepository.profile.hiddenProfileCards, contains('goal'));
    } finally {
      reopenedRepository.dispose();
      await reopenedDatabase.close();
      await tempDirectory.delete(recursive: true);
    }
  });

  test('profile avatar bytes are stored persistently', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'readlog-avatar-test-',
    );
    final storage = CoverStorageService(coversDirectory: tempDirectory);
    final bytes = Uint8List.fromList([1, 2, 3, 4]);

    final path = await storage.persistProfileAvatar(bytes, extension: '.png');

    expect(await File(path).readAsBytes(), bytes);
    await tempDirectory.delete(recursive: true);
  });
}
