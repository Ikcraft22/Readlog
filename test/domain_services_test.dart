import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/services/import_export_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/reading_activity.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/domain/use_cases/library_deduplicator.dart';
import 'package:readlog/domain/use_cases/stats_calculator.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

void main() {
  final readingShelf = Shelf(
    id: 'reading',
    name: 'Leyendo',
    slug: ShelfSlug.reading,
    updatedAt: DateTime.utc(2025),
  );
  final wishlistShelf = Shelf(
    id: 'wishlist',
    name: 'Lista de Deseos',
    slug: ShelfSlug.wishlist,
    updatedAt: DateTime.utc(2025),
  );
  final finishedShelf = Shelf(
    id: 'finished',
    name: 'Terminado',
    slug: ShelfSlug.finished,
    updatedAt: DateTime.utc(2025),
  );

  Book makeBook({
    String id = 'book-1',
    String title = 'Libro',
    String author = 'Autora',
    String shelfId = 'reading',
    DateTime? updatedAt,
    DateTime? deletedAt,
    List<String> genres = const [],
  }) {
    final createdAt = DateTime.utc(2025, 1, 1);
    return Book(
      id: id,
      title: title,
      authors: [author],
      pageCount: 100,
      currentPage: 12,
      shelfId: shelfId,
      genres: genres,
      createdAt: createdAt,
      updatedAt: updatedAt ?? createdAt,
      deletedAt: deletedAt,
    );
  }

  test('statistics exclude wishlist by default and count reading sessions', () {
    final readingBook = makeBook();
    final wishlistBook = makeBook(id: 'wish', shelfId: 'wishlist');
    final session = ReadingSession(
      id: 'session',
      bookId: readingBook.id,
      startedAt: DateTime.utc(2025, 1, 2, 12),
      durationMinutes: 30,
      pagesRead: 12,
      updatedAt: DateTime.utc(2025, 1, 2, 12),
    );

    final stats = StatsCalculator.compute(
      allBooks: [readingBook, wishlistBook],
      shelves: [readingShelf, wishlistShelf],
      sessions: [session],
      quotes: const [],
      filter: const StatsFilter(year: 2025),
      now: DateTime.utc(2025, 1, 3),
    );

    expect(stats.totalBooksFiltered, 1);
    expect(stats.totalPagesRead, 12);
    expect(stats.daysReadCount, 1);
  });

  test('sync merge takes newer entity and preserves deleted tombstone', () {
    final older = makeBook(updatedAt: DateTime.utc(2025, 1, 1));
    final newer = older.copyWith(
      title: 'Eliminado en remoto',
      updatedAt: DateTime.utc(2025, 1, 2),
      deletedAt: DateTime.utc(2025, 1, 2),
    );
    final merged = SyncMerger.merge(
      local: SyncSnapshot(
        exportedAt: DateTime.utc(2025, 1, 1),
        deviceId: 'local',
        books: [older],
      ),
      remote: SyncSnapshot(
        exportedAt: DateTime.utc(2025, 1, 2),
        deviceId: 'remote',
        books: [newer],
      ),
    );

    expect(merged.books, hasLength(1));
    expect(merged.books.single.title, 'Eliminado en remoto');
    expect(merged.books.single.deletedAt, DateTime.utc(2025, 1, 2));
  });

  test('ZIP export round-trips the book CSV and skips existing duplicates', () {
    final book = makeBook(
      title: 'Libro exportado',
      shelfId: 'reading',
      author: 'Autora',
    );
    final zip = ImportExportService.exportZip(
      books: [book],
      shelves: [readingShelf, wishlistShelf],
      sessions: const [],
      quotes: const [],
      goals: const [],
    );

    final imported = ImportExportService.parseImportFile(
      fileName: 'readlog_export.zip',
      bytes: zip,
      existingBooks: const [],
      shelves: [readingShelf, wishlistShelf],
    );
    final duplicate = ImportExportService.parseImportFile(
      fileName: 'readlog_export.zip',
      bytes: zip,
      existingBooks: [book],
      shelves: [readingShelf, wishlistShelf],
    );

    expect(imported.booksToAdd, hasLength(1));
    expect(imported.booksToAdd.single.title, book.title);
    expect(duplicate.booksToAdd, isEmpty);
    expect(duplicate.skippedDuplicates, 1);
  });

  test(
    'Goodreads CSV maps reading status and skips duplicates in the file',
    () {
      const csv =
          'Title,Author,ISBN13,Exclusive Shelf,Number of Pages\n'
          'Libro nuevo,Autora,9781234567890,read,240\n'
          'Libro nuevo,Autora,9781234567890,read,240\n';

      final result = ImportExportService.parseCsv(
        csvText: csv,
        existingBooks: const [],
        shelves: [readingShelf, wishlistShelf, finishedShelf],
      );

      expect(result.sourceName, 'Goodreads');
      expect(result.booksToAdd, hasLength(1));
      expect(result.booksToAdd.single.shelfId, 'finished');
      expect(result.booksToAdd.single.pageCount, 240);
      expect(result.skippedDuplicates, 1);
    },
  );

  test('ZIP without books.csv fails with a format error', () {
    final archive = Archive()
      ..addFile(ArchiveFile('other.csv', 3, [97, 44, 98]));
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));

    expect(
      () => ImportExportService.parseImportFile(
        fileName: 'missing_books.zip',
        bytes: bytes,
        existingBooks: const [],
        shelves: [readingShelf, wishlistShelf],
      ),
      throwsFormatException,
    );
  });

  test('deduplicator finds accent-equivalent author names', () {
    final suggestions = LibraryDeduplicator.analyze([
      makeBook(id: 'a', author: 'Gabriel García Márquez'),
      makeBook(id: 'b', author: 'Gabriel Garcia Marquez'),
    ]);

    final authorSuggestion = suggestions.singleWhere(
      (suggestion) => suggestion.kind == 'author',
    );
    expect(authorSuggestion.variants, hasLength(2));
    expect(authorSuggestion.affectedBookIds, containsAll(['a', 'b']));
  });
}
