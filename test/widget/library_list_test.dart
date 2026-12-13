import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/library/library_screen.dart';

void main() {
  testWidgets('list view displays all required book details', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.runAsync(() async {
      await repository.reloadAll();
      final now = DateTime.now().toUtc();
      await repository.upsertBook(
        Book(
          id: 'list-view-book',
          title: 'Libro multi género',
          authors: const ['Ana Autora', 'Luis Autor'],
          pageCount: 320,
          rating: 4.5,
          shelfId: 'shelf_reading',
          genres: const ['Fantasía', 'Historia', 'Misterio'],
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
      );
      await repository.updateSettings(
        repository.settings.copyWith(layoutMode: ShelfLayoutMode.list),
      );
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
        home: LibraryScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Libro multi género'), findsNWidgets(2));
    expect(find.text('Ana Autora, Luis Autor'), findsOneWidget);
    expect(find.text('Estado: Leyendo'), findsOneWidget);
    expect(find.text('Género: Fantasía'), findsOneWidget);
    expect(find.text('Género: Historia'), findsOneWidget);
    expect(find.text('Género: Misterio'), findsOneWidget);
    expect(find.text('320 pág.'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
  });

  test(
    'list layout preference persists after reopening the database',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-list-layout-test-',
      );
      final databaseFile = File(
        '${directory.path}${Platform.pathSeparator}readlog.sqlite',
      );
      final database = AppDatabase(NativeDatabase(databaseFile));
      final repository = ReadlogRepository(database: database);
      try {
        await repository.reloadAll();
        await repository.updateSettings(
          repository.settings.copyWith(layoutMode: ShelfLayoutMode.list),
        );
      } finally {
        repository.dispose();
        await database.close();
      }

      final reopenedDatabase = AppDatabase(NativeDatabase(databaseFile));
      final reopenedRepository = ReadlogRepository(database: reopenedDatabase);
      try {
        await reopenedRepository.reloadAll();
        expect(reopenedRepository.settings.layoutMode, ShelfLayoutMode.list);
      } finally {
        reopenedRepository.dispose();
        await reopenedDatabase.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
