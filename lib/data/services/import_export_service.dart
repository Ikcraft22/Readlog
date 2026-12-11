import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/catalogs.dart';
import '../../domain/models/book.dart';
import '../../domain/models/goal_and_profile.dart';
import '../../domain/models/reading_activity.dart';
import '../../domain/models/shelf.dart';

class ImportResult {
  const ImportResult({
    required this.booksToAdd,
    required this.skippedDuplicates,
    required this.sourceName,
  });

  final List<Book> booksToAdd;
  final int skippedDuplicates;
  final String sourceName;
}

class ImportExportService {
  const ImportExportService._();
  static const _uuid = Uuid();

  static ImportResult parseImportFile({
    required String fileName,
    required Uint8List bytes,
    required List<Book> existingBooks,
    required List<Shelf> shelves,
  }) {
    final lowerName = fileName.toLowerCase();
    if (!lowerName.endsWith('.zip')) {
      return parseCsv(
        csvText: utf8.decode(bytes),
        existingBooks: existingBooks,
        shelves: shelves,
      );
    }

    final archive = ZipDecoder().decodeBytes(bytes);
    for (final entry in archive.files) {
      if (entry.isFile && entry.name.toLowerCase() == 'books.csv') {
        return parseCsv(
          csvText: utf8.decode(entry.content as List<int>),
          existingBooks: existingBooks,
          shelves: shelves,
        );
      }
    }
    throw const FormatException('El ZIP no contiene books.csv.');
  }

  /// Exporta un ZIP con CSVs: books, quotes_notes, reading_sessions, tags, genres, shelves y goals.
  /// No incluye imágenes de portada (solo enlaces), ajustes ni datos sociales.
  static Uint8List exportZip({
    required List<Book> books,
    required List<Shelf> shelves,
    required List<ReadingSession> sessions,
    required List<QuoteNote> quotes,
    required List<ReadingGoal> goals,
  }) {
    final shelfNameById = {for (final s in shelves) s.id: s.name};
    final archive = Archive();

    void addCsv(String fileName, List<List<dynamic>> rows) {
      final csvStr = const CsvEncoder().convert(rows);
      final bytes = utf8.encode(csvStr);
      archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
    }

    addCsv('books.csv', [
      [
        'id',
        'title',
        'subtitle',
        'authors',
        'isbn10',
        'isbn13',
        'publisher',
        'publishedDate',
        'pageCount',
        'language',
        'format',
        'shelf',
        'rating',
        'currentPage',
        'genres',
        'tags',
        'seriesName',
        'seriesIndex',
        'coverUrl',
        'startedAt',
        'finishedAt',
        'createdAt',
      ],
      ...books.map(
        (b) => [
          b.id,
          b.title,
          b.subtitle ?? '',
          b.authors.join('; '),
          b.isbn10 ?? '',
          b.isbn13 ?? '',
          b.publisher ?? '',
          b.publishedDate ?? '',
          b.pageCount ?? '',
          b.languageCode ?? '',
          b.format.code,
          shelfNameById[b.shelfId] ?? b.shelfId,
          b.rating ?? '',
          b.currentPage,
          b.genres.join('; '),
          b.tags.join('; '),
          b.seriesName ?? '',
          b.seriesIndex ?? '',
          b.coverUrl ?? '',
          b.startedAt?.toIso8601String() ?? '',
          b.finishedAt?.toIso8601String() ?? '',
          b.createdAt.toIso8601String(),
        ],
      ),
    ]);

    addCsv('quotes_notes.csv', [
      [
        'id',
        'bookId',
        'kind',
        'pageNumber',
        'content',
        'isFavorite',
        'createdAt',
      ],
      ...quotes.map(
        (q) => [
          q.id,
          q.bookId,
          q.kind.code,
          q.pageNumber ?? '',
          q.content,
          q.isFavorite,
          q.createdAt.toIso8601String(),
        ],
      ),
    ]);

    addCsv('reading_sessions.csv', [
      [
        'id',
        'bookId',
        'startedAt',
        'endedAt',
        'durationMinutes',
        'pagesRead',
        'isListening',
        'note',
      ],
      ...sessions.map(
        (s) => [
          s.id,
          s.bookId,
          s.startedAt.toIso8601String(),
          s.endedAt?.toIso8601String() ?? '',
          s.durationMinutes,
          s.pagesRead,
          s.isListening,
          s.note ?? '',
        ],
      ),
    ]);

    addCsv('shelves.csv', [
      ['id', 'name', 'slug', 'iconKey', 'colorHex', 'sortOrder'],
      ...shelves.map(
        (s) => [s.id, s.name, s.slug.code, s.iconKey, s.colorHex, s.sortOrder],
      ),
    ]);

    final allGenres = books.expand((b) => b.genres).toSet().toList()..sort();
    addCsv('genres.csv', [
      ['name'],
      ...allGenres.map((g) => [g]),
    ]);

    final allTags = books.expand((b) => b.tags).toSet().toList()..sort();
    addCsv('tags.csv', [
      ['name'],
      ...allTags.map((t) => [t]),
    ]);

    addCsv('goals.csv', [
      [
        'id',
        'title',
        'metric',
        'activityFilter',
        'periodType',
        'startDate',
        'endDate',
        'targetAmount',
        'personalNote',
      ],
      ...goals.map(
        (g) => [
          g.id,
          g.title ?? '',
          g.metric.code,
          g.activityFilter.code,
          g.periodType.code,
          g.startDate.toIso8601String(),
          g.endDate.toIso8601String(),
          g.targetAmount,
          g.personalNote ?? '',
        ],
      ),
    ]);

    final zipped = ZipEncoder().encode(archive);
    return Uint8List.fromList(zipped);
  }

  /// Importa desde Goodreads CSV, StoryGraph CSV, Bookmory CSV o Readlog CSV, omitiendo duplicados.
  static ImportResult parseCsv({
    required String csvText,
    required List<Book> existingBooks,
    required List<Shelf> shelves,
  }) {
    final rows = const CsvDecoder().convert(csvText);
    if (rows.length < 2) {
      return const ImportResult(
        booksToAdd: [],
        skippedDuplicates: 0,
        sourceName: 'CSV vacío',
      );
    }

    final headers = rows.first
        .map((e) => e.toString().trim().toLowerCase())
        .toList();
    final isGoodreads =
        headers.contains('exclusive shelf') ||
        headers.contains('book id') && headers.contains('isbn13');
    final isStoryGraph =
        headers.contains('read status') && headers.contains('isbn/uid');
    final isBookmory =
        headers.contains('reading status') || headers.contains('read pages');

    final sourceName = isGoodreads
        ? 'Goodreads'
        : isStoryGraph
        ? 'StoryGraph'
        : isBookmory
        ? 'Bookmory'
        : 'Readlog / CSV';

    final existingIsbns = <String>{};
    final existingTitleAuthors = <String>{};
    for (final b in existingBooks) {
      if (b.isbn13 != null && b.isbn13!.isNotEmpty) {
        existingIsbns.add(b.isbn13!.replaceAll(RegExp(r'[^0-9Xx]'), ''));
      }
      if (b.isbn10 != null && b.isbn10!.isNotEmpty) {
        existingIsbns.add(b.isbn10!.replaceAll(RegExp(r'[^0-9Xx]'), ''));
      }
      existingTitleAuthors.add(
        '${b.title.toLowerCase().trim()}|${b.primaryAuthor.toLowerCase().trim()}',
      );
    }

    final shelfBySlug = {for (final s in shelves) s.slug: s.id};
    final defaultShelfId = shelfBySlug[ShelfSlug.toRead] ?? shelves.first.id;

    String col(List<dynamic> row, List<String> candidates) {
      for (final c in candidates) {
        final idx = headers.indexOf(c);
        if (idx >= 0 && idx < row.length) {
          return row[idx].toString().trim();
        }
      }
      return '';
    }

    String cleanIsbn(String raw) => raw
        .replaceAll('="', '')
        .replaceAll('"', '')
        .replaceAll(RegExp(r'[^0-9Xx]'), '');

    String resolveShelfId(String rawStatus) {
      final s = rawStatus.toLowerCase();
      if (s.contains('currently') || s.contains('leyendo') || s == 'reading') {
        return shelfBySlug[ShelfSlug.reading] ?? defaultShelfId;
      }
      if (s.contains('read') &&
              !s.contains('to-read') &&
              !s.contains('to read') ||
          s.contains('terminado') ||
          s == 'finished') {
        return shelfBySlug[ShelfSlug.finished] ?? defaultShelfId;
      }
      if (s.contains('dnf') ||
          s.contains('abandon') ||
          s.contains('did not finish')) {
        return shelfBySlug[ShelfSlug.abandoned] ?? defaultShelfId;
      }
      if (s.contains('wish') || s.contains('deseo')) {
        return shelfBySlug[ShelfSlug.wishlist] ?? defaultShelfId;
      }
      return shelfBySlug[ShelfSlug.toRead] ?? defaultShelfId;
    }

    final now = DateTime.now().toUtc();
    final booksToAdd = <Book>[];
    var skipped = 0;

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      final title = col(row, ['title', 'titulo', 'título']);
      if (title.isEmpty) continue;

      final authorRaw = col(row, [
        'author',
        'authors',
        'autores',
        'author l-f',
      ]);
      final authors = authorRaw
          .split(RegExp(r'[;,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final rawIsbn13 = cleanIsbn(col(row, ['isbn13', 'isbn/uid']));
      final rawIsbn10 = cleanIsbn(col(row, ['isbn', 'isbn10']));

      final duplicateByIsbn =
          (rawIsbn13.isNotEmpty && existingIsbns.contains(rawIsbn13)) ||
          (rawIsbn10.isNotEmpty && existingIsbns.contains(rawIsbn10));
      final taKey =
          '${title.toLowerCase()}|${(authors.isEmpty ? 'Autor desconocido' : authors.join(', ')).toLowerCase()}';
      if (duplicateByIsbn || existingTitleAuthors.contains(taKey)) {
        skipped++;
        continue;
      }

      if (rawIsbn13.isNotEmpty) existingIsbns.add(rawIsbn13);
      if (rawIsbn10.isNotEmpty) existingIsbns.add(rawIsbn10);
      existingTitleAuthors.add(taKey);

      final statusRaw = col(row, [
        'exclusive shelf',
        'read status',
        'reading status',
        'shelf',
        'estante',
      ]);
      final ratingRaw = double.tryParse(
        col(row, ['my rating', 'star rating', 'rating']),
      );
      final pagesRaw = int.tryParse(
        col(row, ['number of pages', 'pagecount', 'pages', 'páginas']),
      );
      final genresRaw = col(row, ['genres', 'géneros', 'bookshelves'])
          .split(RegExp(r'[;,]'))
          .map(ReadlogCatalogs.normalizeGenreName)
          .where((g) => g.isNotEmpty)
          .toSet()
          .toList();

      final dateFinished = DateTime.tryParse(
        col(row, [
          'date read',
          'finishedat',
          'last date read',
        ]).replaceAll('/', '-'),
      );
      final dateStarted = DateTime.tryParse(
        col(row, ['startedat', 'date started']).replaceAll('/', '-'),
      );

      final shelfId = resolveShelfId(statusRaw);
      final isFinished = shelfId == shelfBySlug[ShelfSlug.finished];

      booksToAdd.add(
        Book(
          id: _uuid.v4(),
          title: title,
          subtitle: col(row, ['subtitle']).isEmpty
              ? null
              : col(row, ['subtitle']),
          authors: authors,
          isbn10: rawIsbn10.length == 10 ? rawIsbn10 : null,
          isbn13: rawIsbn13.length == 13 ? rawIsbn13 : null,
          publisher: col(row, ['publisher', 'editorial']).isEmpty
              ? null
              : col(row, ['publisher', 'editorial']),
          publishedDate:
              col(row, [
                'original publication year',
                'year published',
                'publisheddate',
              ]).isEmpty
              ? null
              : col(row, [
                  'original publication year',
                  'year published',
                  'publisheddate',
                ]),
          pageCount: pagesRaw,
          languageCode: col(row, ['language', 'idioma']).isEmpty
              ? null
              : col(row, ['language', 'idioma']),
          coverUrl: col(row, ['coverurl']).isEmpty
              ? null
              : col(row, ['coverurl']),
          format: BookFormat.fromCode(col(row, ['format', 'binding'])),
          rating: (ratingRaw != null && ratingRaw > 0) ? ratingRaw : null,
          shelfId: shelfId,
          currentPage: isFinished ? (pagesRaw ?? 0) : 0,
          startedAt: dateStarted,
          finishedAt: dateFinished,
          genres: genresRaw,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    return ImportResult(
      booksToAdd: booksToAdd,
      skippedDuplicates: skipped,
      sourceName: sourceName,
    );
  }
}
