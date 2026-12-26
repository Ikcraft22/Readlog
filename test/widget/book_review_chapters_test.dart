import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/stats_calculator.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/book_detail/book_detail_screen.dart';

void main() {
  test('review and chapter totals persist across database reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-review-persistence-',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    var database = AppDatabase(NativeDatabase(file));
    var repository = ReadlogRepository(database: database);
    try {
      await repository.reloadAll();
      final now = DateTime.utc(2025, 1, 1);
      await repository.upsertBook(
        Book(
          id: 'persistent-review-book',
          title: 'Libro persistente',
          pageCount: 150,
          chaptersTotal: 24,
          review: 'Muy recomendable.',
          shelfId: repository.shelfBySlug(ShelfSlug.reading)!.id,
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
      );
      await repository.logReadingSession(
        bookId: 'persistent-review-book',
        durationMinutes: 30,
        pagesRead: 10,
        chaptersRead: 4,
      );

      repository.dispose();
      await database.close();
      database = AppDatabase(NativeDatabase(file));
      repository = ReadlogRepository(database: database);
      await repository.reloadAll();

      expect(repository.books.single.review, 'Muy recomendable.');
      expect(repository.books.single.chaptersTotal, 24);
      expect(repository.sessions.single.chaptersRead, 4);
    } finally {
      repository.dispose();
      await database.close();
      await directory.delete(recursive: true);
    }
  });

  test('schema v3 migration preserves books and reading sessions', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-chapters-migration-',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    final legacyDatabase = AppDatabase(NativeDatabase(file));
    try {
      await legacyDatabase.select(legacyDatabase.booksTable).get();
      await legacyDatabase
          .into(legacyDatabase.booksTable)
          .insert(
            BooksTableCompanion.insert(
              id: 'legacy-book',
              title: 'Libro anterior',
              pageCount: const Value(240),
              shelfId: 'shelf_reading',
              createdAt: DateTime.utc(2024),
              updatedAt: DateTime.utc(2024),
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.readingSessionsTable)
          .insert(
            ReadingSessionsTableCompanion.insert(
              id: 'legacy-session',
              bookId: 'legacy-book',
              startedAt: DateTime.utc(2024, 1, 2),
              durationMinutes: const Value(25),
              pagesRead: const Value(12),
              updatedAt: DateTime.utc(2024, 1, 2),
            ),
          );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN review',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN chapters_total',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN ebook_path',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN ebook_chapter_index',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN ebook_position_cfi',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN ebook_reader_prefs_json',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE books DROP COLUMN pdf_path',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE reading_sessions DROP COLUMN chapters_read',
      );
      await legacyDatabase.customStatement(
        'ALTER TABLE quote_notes DROP COLUMN chapter_index',
      );
      await legacyDatabase.customStatement('DROP TABLE ebook_bookmarks');

      await legacyDatabase.customStatement('PRAGMA user_version = 3');
    } finally {
      await legacyDatabase.close();
    }

    final upgradedDatabase = AppDatabase(NativeDatabase(file));
    try {
      final book = await upgradedDatabase
          .select(upgradedDatabase.booksTable)
          .getSingle();
      final session = await upgradedDatabase
          .select(upgradedDatabase.readingSessionsTable)
          .getSingle();
      expect(book.title, 'Libro anterior');
      expect(book.pageCount, 240);
      expect(book.chaptersTotal, isNull);
      expect(book.review, isNull);
      expect(session.pagesRead, 12);
      expect(session.chaptersRead, 0);
    } finally {
      await upgradedDatabase.close();
      await directory.delete(recursive: true);
    }
  });

  testWidgets('book editor records review and chapter reading sessions', (
    tester,
  ) async {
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
          id: 'review-chapters-book',
          title: 'Libro con capítulos',
          pageCount: 250,
          shelfId: repository.shelfBySlug(ShelfSlug.reading)!.id,
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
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
        home: BookDetailScreen(
          repository: repository,
          bookId: 'review-chapters-book',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar detalles'));
    await tester.pumpAndSettle();

    final chaptersTotalField = _fieldWithLabel('Capítulos totales (opcional)');
    await tester.ensureVisible(chaptersTotalField);
    await tester.enterText(chaptersTotalField, '18');
    final reviewField = _fieldWithLabel('Reseña personal');
    await tester.ensureVisible(reviewField);
    await tester.enterText(reviewField, 'Una historia memorable.');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    final savedBook = repository.books.single;
    expect(savedBook.chaptersTotal, 18);
    expect(savedBook.review, 'Una historia memorable.');
    await tester.ensureVisible(find.text('Registrar lectura'));
    await tester.tap(find.text('Registrar lectura'));
    await tester.pumpAndSettle();
    final chaptersReadField = _fieldWithLabel('Capítulos leídos (opcional)');
    await tester.ensureVisible(chaptersReadField);
    await tester.enterText(chaptersReadField, '3');
    await tester.tap(find.text('Guardar sesión'));
    await tester.pumpAndSettle();

    expect(repository.sessions.single.chaptersRead, 3);
    final stats = StatsCalculator.compute(
      allBooks: repository.books,
      shelves: repository.shelves,
      sessions: repository.sessions,
      quotes: repository.quotes,
    );
    expect(stats.totalChaptersRead, 3);
  });
}

Finder _fieldWithLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);
