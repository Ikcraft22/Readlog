import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/reading_activity.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

void main() {
  late AppDatabase database;
  late ReadlogRepository repository;
  late Book book;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = ReadlogRepository(database: database);
    await repository.reloadAll();
    final now = DateTime.now().toUtc();
    book = Book(
      id: 'ebook-1',
      title: 'Libro EPUB',
      format: BookFormat.ebook,
      shelfId: repository.shelves.first.id,
      ebookPath: '/tmp/book.epub',
      chaptersTotal: 3,
      createdAt: now,
      updatedAt: now,
    );
    await repository.upsertBook(book, cacheCover: false);
  });

  tearDown(() async {
    repository.dispose();
    await database.close();
  });

  EbookBookmark makeBookmark({int chapter = 1, double scroll = 0.4}) {
    final now = DateTime.now().toUtc();
    return EbookBookmark(
      id: 'bm-$chapter',
      bookId: book.id,
      chapterIndex: chapter,
      scrollFraction: scroll,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('EbookBookmark hace roundtrip JSON', () {
    final bookmark = makeBookmark(chapter: 2, scroll: 0.75);
    final restored = EbookBookmark.fromJson(bookmark.toJson());
    expect(restored.id, bookmark.id);
    expect(restored.chapterIndex, 2);
    expect(restored.scrollFraction, 0.75);
    expect(restored.bookId, book.id);
  });

  test('upsertBookmark persiste y deleteBookmark lo quita', () async {
    await repository.upsertBookmark(makeBookmark());
    expect(repository.bookmarks, hasLength(1));
    expect(repository.bookmarks.single.chapterIndex, 1);

    await repository.deleteBookmark('bm-1');
    expect(repository.bookmarks, isEmpty);
  });

  test('buildSnapshot incluye marcadores y citas con capítulo', () async {
    await repository.upsertBookmark(makeBookmark());
    final now = DateTime.now().toUtc();
    await repository.upsertQuoteNote(
      QuoteNote(
        id: 'q-1',
        bookId: book.id,
        content: 'Una cita del ebook',
        chapterIndex: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final snapshot = await repository.buildSnapshot();
    expect(snapshot.bookmarks, hasLength(1));
    expect(snapshot.bookmarks.single.chapterIndex, 1);
    expect(snapshot.quotes.single.chapterIndex, 2);
    expect(snapshot.quotes.single.pageNumber, isNull);
  });

  test('SyncSnapshot serializa marcadores y QuoteNote.chapterIndex', () {
    final now = DateTime.now().toUtc();
    final snapshot = SyncSnapshot(
      exportedAt: now,
      deviceId: 'dev',
      bookmarks: [makeBookmark()],
      quotes: [
        QuoteNote(
          id: 'q-1',
          bookId: book.id,
          content: 'cita',
          chapterIndex: 3,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );
    final restored = SyncSnapshot.fromJson(snapshot.toJson());
    expect(restored.bookmarks.single.chapterIndex, 1);
    expect(restored.bookmarks.single.scrollFraction, 0.4);
    expect(restored.quotes.single.chapterIndex, 3);
  });

  test('SyncMerger conserva marcadores al fusionar', () {
    final now = DateTime.now().toUtc();
    final local = SyncSnapshot(
      exportedAt: now,
      deviceId: 'a',
      bookmarks: [makeBookmark()],
    );
    final remote = SyncSnapshot(
      exportedAt: now,
      deviceId: 'b',
      bookmarks: [
        EbookBookmark(
          id: 'bm-remote',
          bookId: book.id,
          chapterIndex: 0,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );
    final merged = SyncMerger.merge(local: local, remote: remote);
    expect(merged.bookmarks, hasLength(2));
  });
}
