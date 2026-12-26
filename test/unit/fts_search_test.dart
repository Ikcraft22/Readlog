import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/ui/features/library/library_view_model.dart';

void main() {
  test(
    'FTS search matches titles, authors, and ISBN without accents',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      try {
        await database.select(database.booksTable).get();
        await _insertBook(
          database,
          id: 'book-fts',
          title: 'Café en García',
          authors: const ['Gabriel García Márquez'],
          isbn13: '9788497592208',
        );

        expect(await database.searchBookIds('cafe'), contains('book-fts'));
        expect(await database.searchBookIds('garcia'), contains('book-fts'));
        expect(
          await database.searchBookIds('9788497592208'),
          contains('book-fts'),
        );
        expect(
          await database.searchBookIds('cafe garcía'),
          contains('book-fts'),
        );
        expect(await database.searchBookIds('---'), isEmpty);
        expect(await database.searchBookIds('unrelated'), isEmpty);
      } finally {
        await database.close();
      }
    },
  );

  test('FTS index updates on edits and removes deleted books', () async {
    final database = AppDatabase(NativeDatabase.memory());
    try {
      await database.select(database.booksTable).get();
      await _insertBook(database, id: 'book-edit', title: 'Old title');
      expect(await database.searchBookIds('old'), contains('book-edit'));

      await _insertBook(database, id: 'book-edit', title: 'Nueva edición');
      expect(await database.searchBookIds('old'), isEmpty);
      expect(await database.searchBookIds('edicion'), contains('book-edit'));

      await (database.update(database.booksTable)
            ..where((book) => book.id.equals('book-edit')))
          .write(BooksTableCompanion(deletedAt: Value(DateTime.now().toUtc())));
      expect(await database.searchBookIds('edicion'), isEmpty);
    } finally {
      await database.close();
    }
  });

  test('library view model filters books using FTS matches', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    final viewModel = LibraryViewModel(repository: repository);
    try {
      await database.select(database.booksTable).get();
      await _insertBook(
        database,
        id: 'book-view-model',
        title: 'Café literario',
        authors: const ['García Márquez'],
      );
      await repository.reloadAll();

      viewModel.setSearchQuery('garcia');
      await _waitForSearch(viewModel);
      expect(
        viewModel
            .filterAndSortBooks(repository.books)
            .map((book) => book.id)
            .toList(),
        ['book-view-model'],
      );
    } finally {
      viewModel.dispose();
      repository.dispose();
      await database.close();
    }
  });

  test('schema upgrade creates and backfills the FTS index', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-fts-migration-',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    try {
      final legacyDatabase = AppDatabase(NativeDatabase(file));
      try {
        await legacyDatabase.select(legacyDatabase.booksTable).get();
        await _insertBook(
          legacyDatabase,
          id: 'book-existing',
          title: 'Existing Café',
        );
        await legacyDatabase.customStatement(
          'DROP TRIGGER books_fts_after_insert',
        );
        await legacyDatabase.customStatement(
          'DROP TRIGGER books_fts_after_update',
        );
        await legacyDatabase.customStatement(
          'DROP TRIGGER books_fts_after_delete',
        );
        await legacyDatabase.customStatement('DROP TABLE books_fts');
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
        await legacyDatabase.customStatement('PRAGMA user_version = 2');
      } finally {
        await legacyDatabase.close();
      }

      final upgradedDatabase = AppDatabase(NativeDatabase(file));
      try {
        expect(
          await upgradedDatabase.searchBookIds('cafe'),
          contains('book-existing'),
        );
      } finally {
        await upgradedDatabase.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }
  });
}

Future<void> _waitForSearch(LibraryViewModel viewModel) async {
  if (!viewModel.isSearchLoading) return;

  final completed = Completer<void>();
  void listener() {
    if (!viewModel.isSearchLoading && !completed.isCompleted) {
      completed.complete();
    }
  }

  viewModel.addListener(listener);
  listener();
  try {
    await completed.future.timeout(const Duration(seconds: 5));
  } finally {
    viewModel.removeListener(listener);
  }
}

Future<void> _insertBook(
  AppDatabase database, {
  required String id,
  required String title,
  List<String> authors = const [],
  String? isbn13,
}) async {
  final now = DateTime.now().toUtc();
  await database
      .into(database.booksTable)
      .insertOnConflictUpdate(
        BooksTableCompanion.insert(
          id: id,
          title: title,
          authorsJson: Value(jsonEncode(authors)),
          isbn13: Value(isbn13),
          shelfId: 'shelf_reading',
          createdAt: now,
          updatedAt: now,
        ),
      );
}
