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
    this.ratingsImported = 0,
  });

  final int booksMatchedOrAdded;
  final int highlightsImported;
  final int progressUpdated;
  final int ratingsImported;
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

      // Tabla `content` (ContentType = 6 corresponde a libros en KoboReader.sqlite).
      // Las versiones de firmware difieren en sus columnas, así que se leen
      // solo las que existen y las demás se tratan como vacías.
      final contentColumns = _columnsOf(db, 'content');
      if (!contentColumns.contains('ContentType') ||
          !contentColumns.contains('Title')) {
        throw const FormatException(
          'El archivo no parece una base de datos de Kobo (falta la tabla content o sus columnas básicas).',
        );
      }
      final percentColumn = contentColumns.contains('___PercentRead')
          ? '___PercentRead'
          : (contentColumns.contains('PercentRead') ? 'PercentRead' : null);
      String col(String name, {String? from}) {
        final source = from ?? name;
        return contentColumns.contains(source)
            ? '"$source" AS "$name"'
            : 'NULL AS "$name"';
      }

      final contentRows = db.select('''
        SELECT ${col('ContentID')}, ${col('Title')}, ${col('Attribution')},
               ${col('Publisher')}, ${col('ISBN')}, ${col('ReadStatus')},
               ${percentColumn == null ? 'NULL AS "PercentRead"' : '"$percentColumn" AS "PercentRead"'},
               ${col('Rating')}
        FROM content
        WHERE ContentType = 6 AND Title IS NOT NULL
      ''');

      final existingByIsbn = <String, Book>{
        for (final b in existingBooks)
          for (final code in [b.isbn13, b.isbn10])
            if (code != null && code.isNotEmpty) code: b,
      };
      var ratingsImported = 0;

      for (final row in contentRows) {
        final contentId = row['ContentID']?.toString() ?? '';
        final title = (row['Title']?.toString() ?? '').trim();
        if (title.isEmpty) continue;

        final author = (row['Attribution']?.toString() ?? '').trim();
        final isbn = row['ISBN']?.toString().trim();
        final readStatus = _asInt(row['ReadStatus']) ?? 0;
        final percentRead = (_asInt(row['PercentRead']) ?? 0).clamp(0, 100);
        final rating = _koboRating(row['Rating']);

        final targetShelfId = readStatus == 2 || percentRead >= 100
            ? finishedShelfId
            : (readStatus == 1 || percentRead > 0)
            ? readingShelfId
            : toReadShelfId;

        final existing =
            (isbn != null && isbn.isNotEmpty ? existingByIsbn[isbn] : null) ??
            existingByTitle[title.toLowerCase()];
        if (existing != null) {
          bookIdByContentId[contentId] = existing.id;
          final pageEst = existing.pageCount != null
              ? ((existing.pageCount! * percentRead) / 100).round()
              : existing.currentPage;
          // Una valoración propia nunca se sobrescribe con la de Kobo.
          final newRating = (existing.rating == null && rating != null)
              ? rating
              : null;
          if (pageEst != existing.currentPage ||
              existing.shelfId != targetShelfId ||
              newRating != null) {
            booksOut.add(
              existing.copyWith(
                currentPage: pageEst,
                shelfId: targetShelfId,
                rating: newRating,
                finishedAt: targetShelfId == finishedShelfId
                    ? (existing.finishedAt ?? now)
                    : existing.finishedAt,
                updatedAt: now,
              ),
            );
            if (pageEst != existing.currentPage ||
                existing.shelfId != targetShelfId) {
              progressUpdated++;
            }
            if (newRating != null) ratingsImported++;
          }
        } else {
          final newId = _uuid.v4();
          bookIdByContentId[contentId] = newId;
          if (rating != null) ratingsImported++;
          booksOut.add(
            Book(
              id: newId,
              title: title,
              authors: author.isEmpty ? const [] : [author],
              isbn13: (isbn != null && isbn.length == 13) ? isbn : null,
              isbn10: (isbn != null && isbn.length == 10) ? isbn : null,
              publisher: row['Publisher']?.toString(),
              format: BookFormat.ebook,
              rating: rating,
              shelfId: targetShelfId,
              finishedAt: targetShelfId == finishedShelfId ? now : null,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      // Tabla `Bookmark` (subrayados y anotaciones). Si falta la tabla o alguna
      // columna, simplemente no se importan citas.
      final quotesOut = <QuoteNote>[];
      final bookmarkColumns = _columnsOf(db, 'Bookmark');
      if (bookmarkColumns.contains('VolumeID') &&
          (bookmarkColumns.contains('Text') ||
              bookmarkColumns.contains('Annotation'))) {
        final textExpr = bookmarkColumns.contains('Text')
            ? '"Text"'
            : 'NULL AS "Text"';
        final noteExpr = bookmarkColumns.contains('Annotation')
            ? '"Annotation"'
            : 'NULL AS "Annotation"';
        final bookmarkRows = db.select(
          'SELECT "VolumeID", $textExpr, $noteExpr FROM Bookmark',
        );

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
      }

      return (
        booksToUpsert: booksOut,
        quotesToInsert: quotesOut,
        summary: KoboImportSummary(
          booksMatchedOrAdded: booksOut.length,
          highlightsImported: quotesOut.length,
          progressUpdated: progressUpdated,
          ratingsImported: ratingsImported,
        ),
      );
    } finally {
      db.dispose();
    }
  }

  static Set<String> _columnsOf(sq.Database db, String table) {
    try {
      return {
        for (final row in db.select('PRAGMA table_info("$table")'))
          row['name'].toString(),
      };
    } catch (_) {
      return <String>{};
    }
  }

  static int? _asInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  /// Convierte una valoración de Kobo (0 a 5, a veces con decimales) a una
  /// valoración válida o `null` si no hay ninguna.
  static double? _koboRating(Object? value) {
    final number = value is num
        ? value.toDouble()
        : (value is String ? double.tryParse(value.trim()) : null);
    if (number == null || number <= 0) return null;
    return (number.clamp(0.5, 5.0) * 2).round() / 2;
  }
}
