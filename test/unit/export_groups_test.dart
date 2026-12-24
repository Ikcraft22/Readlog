import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/services/import_export_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/models/reading_activity.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

SyncSnapshot _snapshot() {
  final now = DateTime.utc(2025, 3, 1, 12);
  final book = Book(
    id: 'book-1',
    title: 'Libro',
    shelfId: 'shelf-1',
    createdAt: now,
    updatedAt: now,
  );
  return SyncSnapshot(
    exportedAt: now,
    deviceId: 'device',
    profile: const UserProfile(displayName: 'Lector', username: '@l'),
    settings: const AppSettings(),
    shelves: [
      Shelf(id: 'shelf-1', name: 'Estante', slug: ShelfSlug.custom, updatedAt: now),
    ],
    books: [book],
    bookReads: [
      BookRead(
        id: 'read-1',
        bookId: book.id,
        readNumber: 1,
        status: 'reading',
        updatedAt: now,
      ),
    ],
    sessions: [
      ReadingSession(
        id: 'session-1',
        bookId: book.id,
        bookReadId: 'read-1',
        startedAt: now,
        durationMinutes: 30,
        pagesRead: 20,
        updatedAt: now,
      ),
    ],
    quotes: [
      QuoteNote(
        id: 'quote-1',
        bookId: book.id,
        content: 'Cita',
        kind: QuoteNoteKind.quote,
        createdAt: now,
        updatedAt: now,
      ),
    ],
    purchases: [
      PurchaseRecord(
        id: 'purchase-1',
        bookId: book.id,
        kind: PurchaseKind.gift,
        date: now,
        updatedAt: now,
      ),
    ],
    decorations: [
      ShelfDecoration(
        id: 'deco-1',
        shelfId: 'shelf-1',
        category: 'plant',
        itemKey: 'fern',
        updatedAt: now,
      ),
    ],
    goals: [
      ReadingGoal(
        id: 'goal-1',
        startDate: DateTime.utc(2025),
        endDate: DateTime.utc(2025, 12, 31),
        targetAmount: 10,
        createdAt: now,
        updatedAt: now,
      ),
    ],
    series: [
      BookSeries(id: 'series-1', name: 'Serie', updatedAt: now),
    ],
    genres: [
      CatalogGenreEntry(id: 'genre-1', name: 'Ficción', sortOrder: 0, updatedAt: now),
    ],
    tags: [
      CatalogTagEntry(
        id: 'tag-1',
        name: 'Top',
        colorHex: 0xFF6C8EF5,
        updatedAt: now,
      ),
    ],
  );
}

void main() {
  test('filterSnapshot keeps every group when all are selected', () {
    final filtered = ImportExportService.filterSnapshot(
      _snapshot(),
      ExportGroup.values.toSet(),
    );
    expect(filtered.books, hasLength(1));
    expect(filtered.sessions, hasLength(1));
    expect(filtered.shelves, hasLength(1));
    expect(filtered.genres, hasLength(1));
    expect(filtered.profile, isNotNull);
    expect(filtered.settings, isNotNull);
  });

  test('filterSnapshot empties unselected groups', () {
    final filtered = ImportExportService.filterSnapshot(
      _snapshot(),
      {ExportGroup.books},
    );
    expect(filtered.books, hasLength(1));
    expect(filtered.sessions, isEmpty);
    expect(filtered.quotes, isEmpty);
    expect(filtered.goals, isEmpty);
    expect(filtered.bookReads, isEmpty);
    expect(filtered.shelves, isEmpty);
    expect(filtered.purchases, isEmpty);
    expect(filtered.decorations, isEmpty);
    expect(filtered.series, isEmpty);
    expect(filtered.genres, isEmpty);
    expect(filtered.tags, isEmpty);
    expect(filtered.profile, isNull);
    expect(filtered.settings, isNull);
  });

  test('reading always includes its books', () {
    final filtered = ImportExportService.filterSnapshot(
      _snapshot(),
      {ExportGroup.reading, ExportGroup.account},
    );
    expect(filtered.books, hasLength(1));
    expect(filtered.sessions, hasLength(1));
    expect(filtered.quotes, hasLength(1));
    expect(filtered.goals, hasLength(1));
    expect(filtered.bookReads, hasLength(1));
    expect(filtered.shelves, isEmpty);
    expect(filtered.purchases, isEmpty);
    expect(filtered.profile, isNotNull);
    expect(filtered.settings, isNotNull);
  });

  test('library group keeps catalog entities without books', () {
    final filtered = ImportExportService.filterSnapshot(
      _snapshot(),
      {ExportGroup.library},
    );
    expect(filtered.books, isEmpty);
    expect(filtered.shelves, hasLength(1));
    expect(filtered.purchases, hasLength(1));
    expect(filtered.decorations, hasLength(1));
    expect(filtered.series, hasLength(1));
    expect(filtered.genres, hasLength(1));
    expect(filtered.tags, hasLength(1));
    expect(filtered.sessions, isEmpty);
    expect(filtered.profile, isNull);
  });
}
