import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

void main() {
  test('upgrading migrates legacy system shelf and genre IDs', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-catalog-migration-',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    final legacyDatabase = AppDatabase(NativeDatabase(file));
    final legacyTime = DateTime.now().toUtc().add(const Duration(days: 1));

    try {
      await legacyDatabase.select(legacyDatabase.shelvesTable).get();
      await legacyDatabase
          .into(legacyDatabase.shelvesTable)
          .insert(
            ShelvesTableCompanion.insert(
              id: 'legacy-reading-id',
              name: 'Leyendo personalizado',
              slug: 'reading',
              colorHex: const Value(0xFF123456),
              isSystem: const Value(true),
              updatedAt: legacyTime.add(const Duration(days: 1)),
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.booksTable)
          .insert(
            BooksTableCompanion.insert(
              id: 'book-legacy',
              title: 'Libro',
              shelfId: 'legacy-reading-id',
              createdAt: legacyTime,
              updatedAt: legacyTime,
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.shelfDecorationsTable)
          .insert(
            ShelfDecorationsTableCompanion.insert(
              id: 'decoration-legacy',
              shelfId: 'legacy-reading-id',
              category: 'plant',
              itemKey: 'fern',
              updatedAt: legacyTime,
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.genresTable)
          .insert(
            GenresTableCompanion.insert(
              id: 'legacy-fiction-id',
              name: 'Fiction',
              sortOrder: const Value(20),
              updatedAt: legacyTime.add(const Duration(days: 1)),
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.pendingSyncOpsTable)
          .insert(
            PendingSyncOpsTableCompanion.insert(
              opId: 'pending-shelf',
              entityType: 'shelf',
              entityId: 'legacy-reading-id',
              action: 'upsert',
              createdAt: legacyTime,
            ),
          );
      await legacyDatabase
          .into(legacyDatabase.pendingSyncOpsTable)
          .insert(
            PendingSyncOpsTableCompanion.insert(
              opId: 'pending-genre',
              entityType: 'genre',
              entityId: 'legacy-fiction-id',
              action: 'upsert',
              createdAt: legacyTime,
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

      await legacyDatabase.customStatement('PRAGMA user_version = 1');
    } finally {
      await legacyDatabase.close();
    }

    final upgradedDatabase = AppDatabase(NativeDatabase(file));
    try {
      final readingShelves = await (upgradedDatabase.select(
        upgradedDatabase.shelvesTable,
      )..where((row) => row.slug.equals('reading'))).get();
      expect(readingShelves, hasLength(1));
      expect(readingShelves.single.id, 'shelf_reading');
      expect(readingShelves.single.name, 'Leyendo personalizado');
      expect(readingShelves.single.colorHex, 0xFF123456);

      final book = await upgradedDatabase
          .select(upgradedDatabase.booksTable)
          .getSingle();
      expect(book.shelfId, 'shelf_reading');
      final decoration = await upgradedDatabase
          .select(upgradedDatabase.shelfDecorationsTable)
          .getSingle();
      expect(decoration.shelfId, 'shelf_reading');

      final fictionGenres = await (upgradedDatabase.select(
        upgradedDatabase.genresTable,
      )..where((row) => row.name.equals('Ficción'))).get();
      expect(fictionGenres, hasLength(1));
      expect(fictionGenres.single.id, 'genre_1');
      expect(fictionGenres.single.sortOrder, 0);

      final pendingOps = await upgradedDatabase
          .select(upgradedDatabase.pendingSyncOpsTable)
          .get();
      expect(
        pendingOps.map((operation) => operation.entityId),
        containsAll(['shelf_reading', 'genre_1']),
      );
    } finally {
      await upgradedDatabase.close();
      await directory.delete(recursive: true);
    }
  });

  test('merging two fresh installs keeps one system shelf and genre', () async {
    Future<SyncSnapshot> freshSnapshot() async {
      final database = AppDatabase(NativeDatabase.memory());
      try {
        return await ReadlogRepository(database: database).buildSnapshot();
      } finally {
        await database.close();
      }
    }

    final local = await freshSnapshot();
    final remote = await freshSnapshot();
    final merged = SyncMerger.merge(local: local, remote: remote);

    expect(
      merged.shelves.where((shelf) => shelf.slug.code == 'reading'),
      hasLength(1),
    );
    expect(
      merged.shelves.singleWhere((shelf) => shelf.slug.code == 'reading').id,
      'shelf_reading',
    );
    expect(
      merged.genres.where((genre) => genre.name == 'Ficción'),
      hasLength(1),
    );
    expect(
      merged.genres.singleWhere((genre) => genre.name == 'Ficción').id,
      'genre_1',
    );
  });
}
