import 'package:sqlite3/sqlite3.dart' as sq;
import 'package:uuid/uuid.dart';

import '../../domain/models/book.dart';
import '../../domain/models/reading_activity.dart';
import '../../domain/models/shelf.dart';

class KoboImportSummary {
  const KoboImportSummary({
    required this.booksMatchedOrAdded,
    required this.highlightsImported,
    required this.progressUpdated,
  });

  final int booksMatchedOrAdded;
  final int highlightsImported;
  final int progressUpdated;
}

/// Lee localmente una base de datos `KoboReader.sqlite` para sincronizar progreso,
/// subrayados, notas y valoraciones sin servidores externos.
class KoboImportService {
  const KoboImportService._();
  static const _uuid = Uuid();

  static ({
    List<Book> booksToUpsert,
    List<QuoteNote> quotesToInsert,
    KoboImportSummary summary,
  })
  importFromFile({
    required String sqlitePath,
    required List<Book> existingBooks,
    required List<Shelf> shelves,
  }) {
    final db = sq.sqlite3.open(sqlitePath, mode: sq.OpenMode.readOnly);
    try {
      final shelfBySlug = {for (final s in shelves) s.slug: s.id};
      final readingShelfId = shelfBySlug[ShelfSlug.reading] ?? shelves.first.id;
      final finishedShelfId =
          shelfBySlug[ShelfSlug.finished] ?? shelves.first.id;
      final toReadShelfId = shelfBySlug[ShelfSlug.toRead] ?? shelves.first.id;

      final existingByTitle = <String, Book>{
        for (final b in existingBooks) b.title.toLowerCase().trim(): b,
      };
      final now = DateTime.now().toUtc();

      final booksOut = <Book>[];
      final bookIdByContentId = <String, String>{};
      var progressUpdated = 0;

      // Tabla `content` (ContentType = 6 corresponde a libros en KoboReader.sqlite)
      final contentRows = db.select('''
        SELECT ContentID, Title, Attribution, Publisher, ISBN, ReadStatus, ___PercentRead, DateLastRead
        FROM content
        WHERE ContentType = 6 AND Title IS NOT NULL
      ''');

      for (final row in contentRows) {
        final contentId = row['ContentID']?.toString() ?? '';
        final title = (row['Title']?.toString() ?? '').trim();
        if (title.isEmpty) continue;

        final author = (row['Attribution']?.toString() ?? '').trim();
        final isbn = row['ISBN']?.toString().trim();
        final readStatus = (row['ReadStatus'] as num?)?.toInt() ?? 0;
        final percentRead = (row['___PercentRead'] as num?)?.toInt() ?? 0;

        final targetShelfId = readStatus == 2 || percentRead >= 100
            ? finishedShelfId
            : (readStatus == 1 || percentRead > 0)
            ? readingShelfId
            : toReadShelfId;

        final existing = existingByTitle[title.toLowerCase()];
        if (existing != null) {
          bookIdByContentId[contentId] = existing.id;
          final pageEst = existing.pageCount != null
              ? ((existing.pageCount! * percentRead) / 100).round()
              : existing.currentPage;
          if (pageEst != existing.currentPage ||
              existing.shelfId != targetShelfId) {
            booksOut.add(
              existing.copyWith(
                currentPage: pageEst,
                shelfId: targetShelfId,
                finishedAt: targetShelfId == finishedShelfId
                    ? (existing.finishedAt ?? now)
                    : existing.finishedAt,
                updatedAt: now,
              ),
            );
            progressUpdated++;
          }
        } else {
          final newId = _uuid.v4();
          bookIdByContentId[contentId] = newId;
          booksOut.add(
            Book(
              id: newId,
              title: title,
              authors: author.isEmpty ? const [] : [author],
              isbn13: (isbn != null && isbn.length == 13) ? isbn : null,
              isbn10: (isbn != null && isbn.length == 10) ? isbn : null,
              publisher: row['Publisher']?.toString(),
              format: BookFormat.ebook,
              shelfId: targetShelfId,
              finishedAt: targetShelfId == finishedShelfId ? now : null,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      // Tabla `Bookmark` (subrayados y anotaciones)
      final quotesOut = <QuoteNote>[];
      try {
        final bookmarkRows = db.select('''
          SELECT VolumeID, Text, Annotation, DateCreated
          FROM Bookmark
          WHERE Text IS NOT NULL OR Annotation IS NOT NULL
        ''');

        for (final row in bookmarkRows) {
          final volumeId = row['VolumeID']?.toString() ?? '';
          final bookId = bookIdByContentId[volumeId];
          if (bookId == null) continue;
          final highlight = (row['Text']?.toString() ?? '').trim();
          final note = (row['Annotation']?.toString() ?? '').trim();
          if (highlight.isNotEmpty) {
            quotesOut.add(
              QuoteNote(
                id: _uuid.v4(),
                bookId: bookId,
                content: highlight,
                kind: QuoteNoteKind.quote,
                createdAt: now,
                updatedAt: now,
              ),
            );
          }
          if (note.isNotEmpty) {
            quotesOut.add(
              QuoteNote(
                id: _uuid.v4(),
                bookId: bookId,
                content: note,
                kind: QuoteNoteKind.note,
                createdAt: now,
                updatedAt: now,
              ),
            );
          }
        }
      } catch (_) {
        // Algunas versiones de KoboReader.sqlite no tienen todas las columnas de Bookmark
      }

      return (
        booksToUpsert: booksOut,
        quotesToInsert: quotesOut,
        summary: KoboImportSummary(
          booksMatchedOrAdded: booksOut.length,
          highlightsImported: quotesOut.length,
          progressUpdated: progressUpdated,
        ),
      );
    } finally {
      db.dispose();
    }
  }
}
