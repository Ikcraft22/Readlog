import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/catalogs.dart';
import '../../domain/models/book.dart';
import '../../domain/models/shelf.dart';
import '../../domain/use_cases/sync_merger.dart';

class ImportResult {
  const ImportResult({
    required this.booksToAdd,
    required this.skippedDuplicates,
    required this.sourceName,
    this.backupSnapshot,
    this.mediaAssets = const [],
  });

  final List<Book> booksToAdd;
  final int skippedDuplicates;
  final String sourceName;
  final SyncSnapshot? backupSnapshot;
  final List<BackupMediaAsset> mediaAssets;

  bool get isCompleteBackup => backupSnapshot != null;
}

class BackupMediaAsset {
  const BackupMediaAsset({
    required this.bookId,
    required this.kind,
    required this.extension,
    required this.bytes,
  });

  final String bookId;
  final String kind;
  final String extension;
  final Uint8List bytes;
}

/// Grupos de la exportación selectiva de la biblioteca.
enum ExportGroup { books, reading, library, account }

class ImportExportService {
  const ImportExportService._();
  static const _uuid = Uuid();

  /// Devuelve una copia del snapshot con solo los grupos elegidos.
  ///
  /// Las citas, sesiones, lecturas y metas necesitan sus libros: si se
  /// incluye [ExportGroup.reading], los libros van siempre con ella.
  static SyncSnapshot filterSnapshot(
    SyncSnapshot snapshot,
    Set<ExportGroup> groups,
  ) {
    final includeBooks =
        groups.contains(ExportGroup.books) ||
        groups.contains(ExportGroup.reading);
    final reading = groups.contains(ExportGroup.reading);
    final library = groups.contains(ExportGroup.library);
    final account = groups.contains(ExportGroup.account);
    return SyncSnapshot(
      schemaVersion: snapshot.schemaVersion,
      exportedAt: snapshot.exportedAt,
      deviceId: snapshot.deviceId,
      profile: account ? snapshot.profile : null,
      profileUpdatedAt: account ? snapshot.profileUpdatedAt : null,
      settings: account ? snapshot.settings : null,
      settingsUpdatedAt: account ? snapshot.settingsUpdatedAt : null,
      shelves: library ? snapshot.shelves : const [],
      books: includeBooks ? snapshot.books : const [],
      bookReads: reading ? snapshot.bookReads : const [],
      sessions: reading ? snapshot.sessions : const [],
      quotes: reading ? snapshot.quotes : const [],
      bookmarks: reading ? snapshot.bookmarks : const [],
      purchases: library ? snapshot.purchases : const [],
      decorations: library ? snapshot.decorations : const [],
      goals: reading ? snapshot.goals : const [],
      series: library ? snapshot.series : const [],
      genres: library ? snapshot.genres : const [],
      tags: library ? snapshot.tags : const [],
    );
  }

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
    final backupFiles = archive.files
        .where(
          (entry) =>
              entry.isFile && entry.name.toLowerCase() == 'readlog_backup.json',
        )
        .toList();
    if (backupFiles.length > 1) {
      throw const FormatException(
        'El ZIP contiene más de una copia de Readlog.',
      );
    }
    if (backupFiles.isNotEmpty) {
      try {
        return _parseBackupArchive(archive, backupFiles.single);
      } on TypeError catch (error) {
        throw FormatException('La estructura de la copia no es válida: $error');
      }
    }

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

  /// Exporta CSVs legibles y una copia completa restaurable de Readlog.
  static Uint8List exportZip({
    required SyncSnapshot snapshot,
    List<BackupMediaAsset> mediaAssets = const [],
  }) {
    final books = snapshot.books;
    final shelves = snapshot.shelves;
    final sessions = snapshot.sessions;
    final quotes = snapshot.quotes;
    final bookmarks = snapshot.bookmarks;
    final goals = snapshot.goals;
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
        'chapterIndex',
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
          q.chapterIndex ?? '',
          q.content,
          q.isFavorite,
          q.createdAt.toIso8601String(),
        ],
      ),
    ]);

    addCsv('ebook_bookmarks.csv', [
      ['id', 'bookId', 'chapterIndex', 'scrollFraction', 'label', 'createdAt'],
      ...bookmarks.map(
        (b) => [
          b.id,
          b.bookId,
          b.chapterIndex,
          b.scrollFraction,
          b.label ?? '',
          b.createdAt.toIso8601String(),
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

    final assetsManifest = <Map<String, dynamic>>[];
    final assetKeys = <String>{};
    for (var index = 0; index < mediaAssets.length; index++) {
      final asset = mediaAssets[index];
      if (asset.kind != 'cover' && asset.kind != 'spine') {
        throw ArgumentError.value(
          asset.kind,
          'kind',
          'Tipo de imagen no válido.',
        );
      }
      if (!books.any((book) => book.id == asset.bookId)) {
        throw ArgumentError.value(
          asset.bookId,
          'bookId',
          'La imagen debe pertenecer a un libro exportado.',
        );
      }
      if (!assetKeys.add('${asset.bookId}:${asset.kind}')) {
        throw ArgumentError(
          'Hay más de una imagen ${asset.kind} para el mismo libro.',
        );
      }
      final book = books.singleWhere((book) => book.id == asset.bookId);
      if (asset.kind == 'cover' && book.localCoverPath == null ||
          asset.kind == 'spine' && book.localSpinePath == null) {
        throw ArgumentError(
          'La imagen no corresponde a una ruta local del libro.',
        );
      }
      final extension =
          RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(asset.extension)
          ? asset.extension.toLowerCase()
          : '.img';
      final fileName = 'assets/image_$index$extension';
      archive.addFile(ArchiveFile(fileName, asset.bytes.length, asset.bytes));
      assetsManifest.add({
        'bookId': asset.bookId,
        'kind': asset.kind,
        'extension': extension,
        'file': fileName,
      });
    }

    for (final book in books) {
      if (book.localCoverPath != null &&
          !assetKeys.contains('${book.id}:cover')) {
        throw ArgumentError('Falta una portada local para exportar.');
      }
      if (book.localSpinePath != null &&
          !assetKeys.contains('${book.id}:spine')) {
        throw ArgumentError('Falta un lomo local para exportar.');
      }
    }

    final snapshotJson = snapshot.toJson();
    snapshotJson['books'] = books.map((book) {
      final json = book.toJson();
      json['localCoverPath'] = assetKeys.contains('${book.id}:cover')
          ? 'backup_asset'
          : null;
      json['localSpinePath'] = assetKeys.contains('${book.id}:spine')
          ? 'backup_asset'
          : null;
      return json;
    }).toList();
    final backupJson = utf8.encode(
      jsonEncode({
        'backupVersion': 1,
        'snapshot': snapshotJson,
        'mediaAssets': assetsManifest,
      }),
    );
    archive.addFile(
      ArchiveFile('readlog_backup.json', backupJson.length, backupJson),
    );

    final zipped = ZipEncoder().encode(archive);
    return Uint8List.fromList(zipped);
  }

  static ImportResult _parseBackupArchive(
    Archive archive,
    ArchiveFile backupFile,
  ) {
    final data = jsonDecode(
      utf8.decode(backupFile.content as List<int>),
    ) as Map<String, dynamic>;
    if (data['backupVersion'] != 1) {
      throw const FormatException('La versión de la copia no es compatible.');
    }

    final snapshot = SyncSnapshot.fromJson(
      data['snapshot'] as Map<String, dynamic>,
    );
    final archiveFiles = {
      for (final file in archive.files.where((file) => file.isFile))
        file.name: file,
    };
    final assets = <BackupMediaAsset>[];
    final seenAssets = <String>{};
    final rawAssets = data['mediaAssets'] as List<dynamic>? ?? const [];
    for (final rawAsset in rawAssets) {
      final metadata = rawAsset as Map<String, dynamic>;
      final bookId = metadata['bookId'] as String;
      final kind = metadata['kind'] as String;
      final fileName = metadata['file'] as String;
      final extension = metadata['extension'] as String? ?? '.img';
      if ((kind != 'cover' && kind != 'spine') ||
          !RegExp(r'^assets/[A-Za-z0-9._-]+$').hasMatch(fileName) ||
          !snapshot.books.any((book) => book.id == bookId) ||
          !seenAssets.add('$bookId:$kind')) {
        throw const FormatException('La copia contiene una imagen no válida.');
      }
      final file = archiveFiles[fileName];
      if (file == null) {
        throw const FormatException('Falta una imagen de la copia.');
      }
      assets.add(
        BackupMediaAsset(
          bookId: bookId,
          kind: kind,
          extension: extension,
          bytes: Uint8List.fromList(file.content as List<int>),
        ),
      );
    }

    for (final book in snapshot.books) {
      if (book.localCoverPath != null &&
          !seenAssets.contains('${book.id}:cover')) {
        throw const FormatException('Falta una portada local de la copia.');
      }
      if (book.localSpinePath != null &&
          !seenAssets.contains('${book.id}:spine')) {
        throw const FormatException('Falta un lomo local de la copia.');
      }
    }

    return ImportResult(
      booksToAdd: const [],
      skippedDuplicates: 0,
      sourceName: 'Copia completa de Readlog',
      backupSnapshot: snapshot,
      mediaAssets: assets,
    );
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
