import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/constants/catalogs.dart';
import '../../domain/models/book.dart';
import '../../domain/models/goal_and_profile.dart';
import '../../domain/models/reading_activity.dart';
import '../../domain/models/shelf.dart';
import '../../domain/use_cases/cover_color.dart';
import '../../domain/use_cases/sync_merger.dart';
import '../local/app_database.dart';
import '../services/cover_storage_service.dart';
import '../services/google_drive_sync_service.dart';
import '../services/import_export_service.dart';

/// Repositorio principal Local-First de Readlog.
///
/// Centraliza lecturas/escrituras en SQLite (Drift), expone streams y estado
/// para ViewModels, encola cambios locales y coordina push/pull con Google Drive.
class ReadlogRepository extends ChangeNotifier {
  ReadlogRepository({
    required AppDatabase database,
    GoogleDriveSyncService? driveService,
    CoverStorageService? coverService,
  }) : _db = database,
       _drive = driveService ?? GoogleDriveSyncService(),
       _covers = coverService ?? CoverStorageService();

  static const _uuid = Uuid();

  final AppDatabase _db;
  final GoogleDriveSyncService _drive;
  final CoverStorageService _covers;

  List<Shelf> _shelves = const [];
  List<Book> _books = const [];
  List<BookRead> _bookReads = const [];
  List<ReadingSession> _sessions = const [];
  List<QuoteNote> _quotes = const [];
  List<EbookBookmark> _bookmarks = const [];
  List<PurchaseRecord> _purchases = const [];
  List<ShelfDecoration> _decorations = const [];
  List<ReadingGoal> _goals = const [];
  List<BookSeries> _series = const [];
  List<String> _recentSearches = const [];
  List<String> _genresCatalog = List.of(ReadlogCatalogs.defaultGenres);
  List<String> _tagsCatalog = const [];
  Map<String, int> _seriesTotalCounts = const {};

  UserProfile _profile = const UserProfile();
  AppSettings _settings = const AppSettings();

  SyncConnectionState _syncState = SyncConnectionState.disconnected;
  DriveSyncAccount? _driveAccount;
  DateTime? _lastSyncAt;
  String? _syncError;
  Timer? _pushDebounce;
  bool _initialized = false;
  bool _syncInProgress = false;
  bool _restoringCovers = false;

  List<Shelf> get shelves => _shelves;
  List<Book> get books => _books;
  List<BookRead> get bookReads => _bookReads;
  List<ReadingSession> get sessions => _sessions;
  List<QuoteNote> get quotes => _quotes;
  List<EbookBookmark> get bookmarks => _bookmarks;
  List<PurchaseRecord> get purchases => _purchases;
  List<ShelfDecoration> get decorations => _decorations;
  List<ReadingGoal> get goals => _goals;
  List<BookSeries> get series => _series;
  List<String> get recentSearches => _recentSearches;
  List<String> get genresCatalog => _genresCatalog;
  List<String> get tagsCatalog => _tagsCatalog;
  Map<String, int> get seriesTotalCounts => _seriesTotalCounts;

  UserProfile get profile => _profile;
  AppSettings get settings => _settings;

  SyncConnectionState get syncState => _syncState;
  DriveSyncAccount? get driveAccount => _driveAccount;
  DateTime? get lastSyncAt => _lastSyncAt;
  String? get syncError => _syncError;
  bool get isInitialized => _initialized;

  GoogleDriveSyncService get driveService => _drive;
  CoverStorageService get coverService => _covers;

  Future<void> initialize() async {
    await reloadAll();
    unawaited(restoreMissingCovers());
    _driveAccount = await _drive.getSavedAccount();
    if (_driveAccount != null) {
      _syncState = SyncConnectionState.idle;
      notifyListeners();
      // Pull silencioso al iniciar si hay sesión de Google Drive activa
      unawaited(syncWithDrive());
    }
    _initialized = true;
    notifyListeners();
  }

  /// Vuelve a descargar las portadas cuyo archivo local ya no existe (por
  /// ejemplo tras reinstalar la app o restaurar desde Drive, que traen la ruta
  /// pero no la imagen). Solo actualiza la ruta local: no cambia `updatedAt` ni
  /// encola sincronización, porque la ruta es propia de cada dispositivo.
  Future<void> restoreMissingCovers() async {
    if (kIsWeb || _restoringCovers) return;
    _restoringCovers = true;
    try {
      var changed = false;
      for (final book in List<Book>.of(_books)) {
        final url = book.coverUrl;
        if (url == null || url.trim().isEmpty) continue;
        final path = book.localCoverPath;
        if (path != null && path.isNotEmpty && File(path).existsSync()) {
          continue;
        }
        final cached = await _covers.cacheNetworkCover(url, book.id);
        if (cached == null) continue;
        await (_db.update(_db.booksTable)..where((t) => t.id.equals(book.id)))
            .write(BooksTableCompanion(localCoverPath: Value(cached)));
        changed = true;
      }
      if (changed) await reloadAll();
    } catch (_) {
      // Las portadas son un extra: un fallo de red no debe afectar a la app.
    } finally {
      _restoringCovers = false;
    }
  }

  /// Sincroniza las imágenes propias de los libros (portadas y lomos
  /// elegidos a mano o restaurados) con Drive: sube las que solo existen en
  /// este dispositivo y descarga las que publicó otro, que tienen prioridad
  /// sobre la portada de `coverUrl`. Las imágenes son un extra: ningún fallo
  /// debe romper la sincronización.
  Future<void> _syncDriveMediaFiles() async {
    if (kIsWeb) return;
    final List<RemoteMediaFile> remoteFiles;
    try {
      remoteFiles = await _drive.listRemoteMediaFiles();
    } catch (_) {
      return;
    }

    final remoteByKey = <String, RemoteMediaFile>{};
    for (final file in remoteFiles) {
      final key = '${file.bookId}:${file.kind}';
      final current = remoteByKey[key];
      if (current == null || file.modifiedTime.isAfter(current.modifiedTime)) {
        remoteByKey[key] = file;
      }
    }

    var localChanged = false;
    final activeBookIds = <String>{};
    for (final book in _books) {
      activeBookIds.add(book.id);
      try {
        final coverChanged = await _syncBookImageFile(
          book: book,
          kind: 'cover',
          localPath: book.localCoverPath,
          isAuto: CoverStorageService.isNetworkCachedCover(
            book.localCoverPath,
            bookId: book.id,
            coverUrl: book.coverUrl,
          ),
          remote: remoteByKey['${book.id}:cover'],
        );
        final spineChanged = await _syncBookImageFile(
          book: book,
          kind: 'spine',
          localPath: book.localSpinePath,
          isAuto: false,
          remote: remoteByKey['${book.id}:spine'],
        );
        localChanged = localChanged || coverChanged || spineChanged;
      } catch (_) {
        // Un libro con imagen fallida no impide sincronizar el resto.
      }
    }

    // Imágenes remotas de libros ya borrados: se limpian de Drive.
    final deletedFileIds = <String>{};
    for (final entry in remoteByKey.entries) {
      final bookId = entry.key.substring(0, entry.key.indexOf(':'));
      if (activeBookIds.contains(bookId)) continue;
      deletedFileIds.add(entry.value.fileId);
    }
    for (final fileId in deletedFileIds) {
      try {
        await _drive.deleteRemoteFile(fileId);
      } catch (_) {}
    }

    if (localChanged) await reloadAll();
  }

  /// Sincroniza una imagen propia del libro (`kind`: `cover` o `spine`) con
  /// Drive. Devuelve `true` si la ruta local en la base de datos cambió.
  Future<bool> _syncBookImageFile({
    required Book book,
    required String kind,
    required String? localPath,
    required bool isAuto,
    required RemoteMediaFile? remote,
  }) async {
    final hasLocalFile =
        localPath != null &&
        localPath.isNotEmpty &&
        await File(localPath).exists();

    if (hasLocalFile && !isAuto) {
      // Imagen propia: se sube si falta en Drive o si el contenido difiere.
      final bytes = await File(localPath).readAsBytes();
      final remoteMd5 = remote?.md5Checksum;
      if (remote == null ||
          remoteMd5 == null ||
          remoteMd5 != md5.convert(bytes).toString()) {
        await _drive.pushMediaFile(
          kind: kind,
          bookId: book.id,
          bytes: bytes,
          extension: p.extension(localPath),
        );
      }
      return false;
    }

    if (remote == null) return false;

    // La imagen publicada en Drive manda sobre la de `coverUrl` (portadas) o
    // sobre una ruta local inexistente (lomos): se descarga y se persiste
    // como imagen propia del libro.
    final bytes = await _drive.downloadRemoteFile(remote.fileId);
    if (bytes == null || bytes.isEmpty) return false;
    final saved = await _covers.persistBackupImage(
      bytes,
      kind: kind,
      extension: remote.extension,
    );
    await (_db.update(
      _db.booksTable,
    )..where((t) => t.id.equals(book.id))).write(
      kind == 'cover'
          ? BooksTableCompanion(localCoverPath: Value(saved))
          : BooksTableCompanion(localSpinePath: Value(saved)),
    );
    return true;
  }

  Future<void> reloadAll() async {
    final shelfRows =
        await (_db.select(_db.shelvesTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    _shelves = shelfRows.map(_db.shelfFromRow).toList();

    final bookRows =
        await (_db.select(_db.booksTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.manualOrder)]))
            .get();
    _books = bookRows.map(_db.bookFromRow).toList();

    final readRows = await (_db.select(
      _db.bookReadsTable,
    )..where((t) => t.deletedAt.isNull())).get();
    _bookReads = readRows.map(_db.bookReadFromRow).toList();

    final sessionRows =
        await (_db.select(_db.readingSessionsTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
            .get();
    _sessions = sessionRows.map(_db.sessionFromRow).toList();

    final quoteRows =
        await (_db.select(_db.quoteNotesTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    _quotes = quoteRows.map(_db.quoteNoteFromRow).toList();

    final bookmarkRows =
        await (_db.select(_db.ebookBookmarksTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
            .get();
    _bookmarks = bookmarkRows.map(_db.bookmarkFromRow).toList();

    final purchaseRows =
        await (_db.select(_db.purchaseRecordsTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.date)]))
            .get();
    _purchases = purchaseRows.map(_db.purchaseFromRow).toList();

    final decoRows = await (_db.select(
      _db.shelfDecorationsTable,
    )..where((t) => t.deletedAt.isNull())).get();
    _decorations = decoRows.map(_db.decorationFromRow).toList();

    final goalRows =
        await (_db.select(_db.readingGoalsTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    _goals = goalRows.map(_db.goalFromRow).toList();

    final seriesRows =
        await (_db.select(_db.seriesTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    _series = seriesRows.map(_db.seriesFromRow).toList();

    final recentRows =
        await (_db.select(_db.recentSearchesTable)
              ..orderBy([(t) => OrderingTerm.desc(t.searchedAt)])
              ..limit(12))
            .get();
    _recentSearches = recentRows.map((r) => r.query).toList();

    final genreRows =
        await (_db.select(_db.genresTable)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    _genresCatalog = genreRows.map((r) => r.name).toList();
    final tagRows = await (_db.select(
      _db.tagsTable,
    )..where((t) => t.deletedAt.isNull())).get();
    final allTags = {
      ...tagRows.map((r) => r.name),
      ..._books.expand((book) => book.tags),
    }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final tagOrderPref = await (_db.select(
      _db.appPreferencesTable,
    )..where((t) => t.key.equals('tags_order'))).getSingleOrNull();
    if (tagOrderPref != null) {
      final savedOrder = (jsonDecode(tagOrderPref.valueJson) as List)
          .cast<String>();
      final orderMap = {
        for (var i = 0; i < savedOrder.length; i++)
          savedOrder[i].toLowerCase(): i,
      };
      allTags.sort((a, b) {
        final ai = orderMap[a.toLowerCase()];
        final bi = orderMap[b.toLowerCase()];
        if (ai != null && bi != null) return ai.compareTo(bi);
        if (ai != null) return -1;
        if (bi != null) return 1;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });
    }
    _tagsCatalog = allTags;
    final seriesCountsPref = await (_db.select(
      _db.appPreferencesTable,
    )..where((t) => t.key.equals('series_total_counts'))).getSingleOrNull();
    if (seriesCountsPref != null) {
      final raw =
          jsonDecode(seriesCountsPref.valueJson) as Map<String, dynamic>;
      _seriesTotalCounts = {
        for (final entry in raw.entries)
          if (entry.value is num) entry.key: (entry.value as num).toInt(),
      };
    } else {
      _seriesTotalCounts = const {};
    }

    await _loadPreferences();
    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    final prefs = await _db.select(_db.appPreferencesTable).get();
    for (final row in prefs) {
      if (row.key == 'user_profile') {
        _profile = UserProfile.fromJson(
          jsonDecode(row.valueJson) as Map<String, dynamic>,
        );
      } else if (row.key == 'app_settings') {
        _settings = AppSettings.fromJson(
          jsonDecode(row.valueJson) as Map<String, dynamic>,
        );
      } else if (row.key == 'last_sync_at') {
        _lastSyncAt = DateTime.tryParse(jsonDecode(row.valueJson) as String);
      }
    }
  }

  // --- Consultas útiles ---

  Future<Set<String>> searchBookIds(String query) => _db.searchBookIds(query);

  Shelf? shelfBySlug(ShelfSlug slug) {
    for (final s in _shelves) {
      if (s.slug == slug) return s;
    }
    return null;
  }

  Shelf? shelfById(String id) {
    for (final s in _shelves) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Book> booksForShelf(String shelfId) =>
      _books.where((b) => b.shelfId == shelfId).toList();

  bool isBookInLibrary({
    String? isbn13,
    String? isbn10,
    required String title,
  }) {
    final clean13 = isbn13?.replaceAll(RegExp(r'[^0-9Xx]'), '');
    final clean10 = isbn10?.replaceAll(RegExp(r'[^0-9Xx]'), '');
    final titleLower = title.toLowerCase().trim();
    return _books.any((b) {
      if (clean13 != null && clean13.isNotEmpty && b.isbn13 == clean13) {
        return true;
      }
      if (clean10 != null && clean10.isNotEmpty && b.isbn10 == clean10) {
        return true;
      }
      return b.title.toLowerCase().trim() == titleLower;
    });
  }

  List<String> get allAuthors {
    final set = <String>{};
    for (final b in _books) {
      for (final a in b.authors) {
        if (a.trim().isNotEmpty) set.add(a.trim());
      }
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get allTags {
    final set = <String>{};
    for (final b in _books) {
      for (final t in b.tags) {
        if (t.trim().isNotEmpty) set.add(t.trim());
      }
    }
    final list = set.toList()..sort();
    return list;
  }

  // --- Mutaciones de Libros ---

  Future<Book> upsertBook(Book book, {bool cacheCover = true}) async {
    final now = DateTime.now().toUtc();
    var finalBook = book.copyWith(
      genres: book.genres
          .map(ReadlogCatalogs.normalizeGenreName)
          .where((g) => g.isNotEmpty)
          .toSet()
          .toList(),
      spineColorHex:
          book.spineColorHex ??
          CoverStorageService.deterministicSpineColor(book.title),
      updatedAt: now,
    );

    if (cacheCover &&
        finalBook.coverUrl != null &&
        finalBook.localCoverPath == null) {
      final cached = await _covers.cacheNetworkCover(
        finalBook.coverUrl!,
        finalBook.id,
      );
      if (cached != null) {
        finalBook = finalBook.copyWith(localCoverPath: cached);
        // Libro sin color propio: se toma de la portada recién descargada.
        if (book.spineColorHex == null && _settings.extractCoverColors) {
          final color = await _coverColorFromFile(cached);
          if (color != null) {
            finalBook = finalBook.copyWith(spineColorHex: color);
          }
        }
      }
    }

    await _db
        .into(_db.booksTable)
        .insertOnConflictUpdate(
          BooksTableCompanion.insert(
            id: finalBook.id,
            title: finalBook.title,
            subtitle: Value(finalBook.subtitle),
            authorsJson: Value(jsonEncode(finalBook.authors)),
            isbn10: Value(finalBook.isbn10),
            isbn13: Value(finalBook.isbn13),
            publisher: Value(finalBook.publisher),
            publishedDate: Value(finalBook.publishedDate),
            pageCount: Value(finalBook.pageCount),
            chaptersTotal: Value(finalBook.chaptersTotal),
            languageCode: Value(finalBook.languageCode),
            description: Value(finalBook.description),
            review: Value(finalBook.review),
            coverUrl: Value(finalBook.coverUrl),
            localCoverPath: Value(finalBook.localCoverPath),
            localSpinePath: Value(finalBook.localSpinePath),
            spineColorHex: Value(finalBook.spineColorHex),
            formatCode: Value(finalBook.format.code),
            seriesId: Value(finalBook.seriesId),
            seriesName: Value(finalBook.seriesName),
            seriesIndex: Value(finalBook.seriesIndex),
            rating: Value(finalBook.rating),
            averageExternalRating: Value(finalBook.averageExternalRating),
            isFavorite: Value(finalBook.isFavorite),
            isPrivate: Value(finalBook.isPrivate),
            shelfId: finalBook.shelfId,
            manualOrder: Value(finalBook.manualOrder),
            stackGroupId: Value(finalBook.stackGroupId),
            currentPage: Value(finalBook.currentPage),
            currentDurationMinutes: Value(finalBook.currentDurationMinutes),
            startedAt: Value(finalBook.startedAt),
            finishedAt: Value(finalBook.finishedAt),
            lastReadAt: Value(finalBook.lastReadAt),
            ebookPath: Value(finalBook.ebookPath),
            pdfPath: Value(finalBook.pdfPath),
            ebookChapterIndex: Value(finalBook.ebookChapterIndex),
            ebookPositionCfi: Value(finalBook.ebookPositionCfi),
            ebookReaderPrefsJson: Value(finalBook.ebookReaderPrefsJson),
            genresJson: Value(jsonEncode(finalBook.genres)),
            tagsJson: Value(jsonEncode(finalBook.tags)),
            createdAt: finalBook.createdAt,
            updatedAt: finalBook.updatedAt,
            deletedAt: Value(finalBook.deletedAt),
          ),
        );

    await _enqueueSync('book', finalBook.id, 'upsert');
    await reloadAll();
    return finalBook;
  }

  /// Libros con portada cuyo color sigue siendo el asignado por el título.
  /// Los que tienen foto de lomo conservan el color del lomo.
  List<Book> get booksPendingCoverColor => [
    for (final book in _books)
      if (_needsCoverColor(book)) book,
  ];

  bool _needsCoverColor(Book book) {
    if (book.localSpinePath?.isNotEmpty ?? false) return false;
    final hasCover =
        (book.localCoverPath?.isNotEmpty ?? false) ||
        (book.coverUrl?.trim().isNotEmpty ?? false);
    return hasCover &&
        (book.spineColorHex == null ||
            book.spineColorHex ==
                CoverStorageService.deterministicSpineColor(book.title));
  }

  /// Genera el color de los libros pendientes. Devuelve cuántos cambiaron; los
  /// que no tienen una portada legible siguen pendientes.
  Future<int> generateCoverColors() async {
    if (kIsWeb) return 0;
    var updated = 0;
    for (final book in booksPendingCoverColor) {
      var path = book.localCoverPath;
      if (path == null || !File(path).existsSync()) {
        path = await _covers.cacheNetworkCover(book.coverUrl ?? '', book.id);
      }
      if (path == null) continue;
      final color = await _coverColorFromFile(path);
      if (color == null) continue;
      await upsertBook(
        book.copyWith(localCoverPath: path, spineColorHex: color),
        cacheCover: false,
      );
      updated++;
    }
    return updated;
  }

  Future<int?> _coverColorFromFile(String path) async {
    try {
      return await compute(dominantCoverColor, await File(path).readAsBytes());
    } on FileSystemException {
      return null;
    }
  }

  Future<void> deleteBooks(List<String> bookIds) async {
    final now = DateTime.now().toUtc();
    for (final id in bookIds) {
      await (_db.update(_db.booksTable)..where((t) => t.id.equals(id))).write(
        BooksTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await _enqueueSync('book', id, 'delete');
    }
    await reloadAll();
  }

  Future<void> moveBooksToShelf(
    List<String> bookIds,
    String targetShelfId,
  ) async {
    final targetShelf = shelfById(targetShelfId);
    final now = DateTime.now().toUtc();
    for (final id in bookIds) {
      final book = _books.firstWhere((b) => b.id == id);
      var updated = book.copyWith(
        shelfId: targetShelfId,
        clearStackGroup: true,
        updatedAt: now,
      );
      if (targetShelf?.slug == ShelfSlug.reading && updated.startedAt == null) {
        updated = updated.copyWith(startedAt: now);
      } else if (targetShelf?.slug == ShelfSlug.finished) {
        updated = updated.copyWith(
          finishedAt: updated.finishedAt ?? now,
          startedAt: updated.startedAt ?? now,
          currentPage: updated.pageCount ?? updated.currentPage,
        );
      }
      await upsertBook(updated, cacheCover: false);
    }
  }

  Future<void> batchUpdateBooks(
    List<String> bookIds,
    Book Function(Book current) transform,
  ) async {
    for (final id in bookIds) {
      final idx = _books.indexWhere((b) => b.id == id);
      if (idx == -1) continue;
      await upsertBook(transform(_books[idx]), cacheCover: false);
    }
  }

  // --- Lecturas, Sesiones y Relecturas ---

  Future<void> logReadingSession({
    required String bookId,
    required int durationMinutes,
    required int pagesRead,
    int chaptersRead = 0,
    int? newCurrentPage,
    bool isListening = false,
    String? note,
    DateTime? startedAt,
  }) async {
    final now = DateTime.now().toUtc();
    final sessionStart =
        startedAt ?? now.subtract(Duration(minutes: durationMinutes));
    final idx = _books.indexWhere((b) => b.id == bookId);
    if (idx == -1) return;
    final book = _books[idx];

    final startP = book.currentPage;
    final endP =
        newCurrentPage ??
        (book.pageCount != null
            ? (startP + pagesRead).clamp(0, book.pageCount!)
            : startP + pagesRead);

    final session = ReadingSession(
      id: _uuid.v4(),
      bookId: bookId,
      startedAt: sessionStart,
      endedAt: now,
      durationMinutes: durationMinutes,
      pagesRead: pagesRead,
      chaptersRead: chaptersRead.clamp(0, 99999).toInt(),
      startPage: startP,
      endPage: endP,
      isListening: isListening,
      note: note,
      updatedAt: now,
    );

    await _db
        .into(_db.readingSessionsTable)
        .insert(
          ReadingSessionsTableCompanion.insert(
            id: session.id,
            bookId: session.bookId,
            bookReadId: Value(session.bookReadId),
            startedAt: session.startedAt,
            endedAt: Value(session.endedAt),
            durationMinutes: Value(session.durationMinutes),
            pagesRead: Value(session.pagesRead),
            chaptersRead: Value(session.chaptersRead),
            startPage: Value(session.startPage),
            endPage: Value(session.endPage),
            isListening: Value(session.isListening),
            note: Value(session.note),
            updatedAt: session.updatedAt,
          ),
        );

    final finishedShelf = shelfBySlug(ShelfSlug.finished);
    final readingShelf = shelfBySlug(ShelfSlug.reading);
    final completed =
        book.pageCount != null &&
        book.pageCount! > 0 &&
        endP >= book.pageCount!;

    var updatedBook = book.copyWith(
      currentPage: endP,
      currentDurationMinutes: book.currentDurationMinutes + durationMinutes,
      startedAt: book.startedAt ?? sessionStart,
      lastReadAt: now,
      updatedAt: now,
    );

    if (completed && finishedShelf != null) {
      updatedBook = updatedBook.copyWith(
        shelfId: finishedShelf.id,
        finishedAt: now,
      );
    } else if (!completed &&
        readingShelf != null &&
        shelfById(book.shelfId)?.slug == ShelfSlug.toRead) {
      updatedBook = updatedBook.copyWith(shelfId: readingShelf.id);
    }

    await _enqueueSync('session', session.id, 'upsert');
    await upsertBook(updatedBook, cacheCover: false);
  }

  Future<void> startReread(String bookId) async {
    final idx = _books.indexWhere((b) => b.id == bookId);
    if (idx == -1) return;
    final book = _books[idx];
    final now = DateTime.now().toUtc();

    final existingReads = _bookReads.where((r) => r.bookId == bookId).toList();
    final nextNum = existingReads.isEmpty
        ? (book.finishedAt != null ? 2 : 1)
        : (existingReads
                  .map((r) => r.readNumber)
                  .reduce((a, b) => a > b ? a : b) +
              1);

    if (existingReads.isEmpty && book.finishedAt != null) {
      final finishedReadId = _uuid.v4();
      await _db
          .into(_db.bookReadsTable)
          .insert(
            BookReadsTableCompanion.insert(
              id: finishedReadId,
              bookId: bookId,
              readNumber: 1,
              status: 'finished',
              startedAt: Value(book.startedAt),
              finishedAt: Value(book.finishedAt),
              updatedAt: now,
            ),
          );
      await _enqueueSync('book_read', finishedReadId, 'upsert');
    }

    final reread = BookRead(
      id: _uuid.v4(),
      bookId: bookId,
      readNumber: nextNum,
      status: 'reading',
      startedAt: now,
      updatedAt: now,
    );
    await _db
        .into(_db.bookReadsTable)
        .insert(
          BookReadsTableCompanion.insert(
            id: reread.id,
            bookId: reread.bookId,
            readNumber: reread.readNumber,
            status: reread.status,
            startedAt: Value(reread.startedAt),
            updatedAt: reread.updatedAt,
          ),
        );
    await _enqueueSync('book_read', reread.id, 'upsert');

    final readingShelf = shelfBySlug(ShelfSlug.reading);
    await upsertBook(
      book.copyWith(
        shelfId: readingShelf?.id ?? book.shelfId,
        currentPage: 0,
        startedAt: now,
        clearFinishedAt: true,
        updatedAt: now,
      ),
      cacheCover: false,
    );
  }

  // --- Estantes y Decoraciones ---

  Future<Shelf> upsertShelf(Shelf shelf) async {
    final now = DateTime.now().toUtc();
    final updated = shelf.copyWith(updatedAt: now);
    await _db
        .into(_db.shelvesTable)
        .insertOnConflictUpdate(
          ShelvesTableCompanion.insert(
            id: updated.id,
            name: updated.name,
            slug: updated.slug.code,
            iconKey: Value(updated.iconKey),
            colorHex: Value(updated.colorHex),
            shelfBoardColorHex: Value(updated.shelfBoardColorHex),
            sortOrder: Value(updated.sortOrder),
            isVisibleWhenEmpty: Value(updated.isVisibleWhenEmpty),
            isHidden: Value(updated.isHidden),
            isSystem: Value(updated.isSystem),
            preferredSortCode: Value(updated.preferredSortCode),
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('shelf', updated.id, 'upsert');
    await reloadAll();
    return updated;
  }

  Future<void> createCustomShelf(
    String name, {
    String iconKey = 'auto_stories',
    int colorHex = 0xFF6C8EF5,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('Shelf name is empty');
    final now = DateTime.now().toUtc();
    await upsertShelf(
      Shelf(
        id: _uuid.v4(),
        name: cleanName,
        slug: ShelfSlug.custom,
        iconKey: iconKey,
        colorHex: colorHex,
        sortOrder: _shelves.length,
        updatedAt: now,
      ),
    );
  }

  Future<void> reorderShelves(List<Shelf> orderedShelves) async {
    final now = DateTime.now().toUtc();
    for (var index = 0; index < orderedShelves.length; index++) {
      final shelf = orderedShelves[index];
      await (_db.update(
        _db.shelvesTable,
      )..where((t) => t.id.equals(shelf.id))).write(
        ShelvesTableCompanion(sortOrder: Value(index), updatedAt: Value(now)),
      );
      await _enqueueSync('shelf', shelf.id, 'upsert');
    }
    await reloadAll();
  }

  Future<void> deleteShelf(Shelf shelf) async {
    if (shelf.isSystem) {
      throw StateError('System shelves cannot be deleted');
    }
    final fallback = shelfBySlug(ShelfSlug.toRead);
    if (fallback == null || fallback.id == shelf.id) {
      throw StateError('A fallback shelf is not available');
    }
    final bookIds = booksForShelf(shelf.id).map((book) => book.id).toList();
    if (bookIds.isNotEmpty) {
      await moveBooksToShelf(bookIds, fallback.id);
    }
    final decorations = _decorations
        .where((decoration) => decoration.shelfId == shelf.id)
        .toList();
    for (final decoration in decorations) {
      await deleteDecoration(decoration.id);
    }
    await upsertShelf(shelf.copyWith(deletedAt: DateTime.now().toUtc()));
  }

  Future<void> upsertDecoration(ShelfDecoration decoration) async {
    final now = DateTime.now().toUtc();
    final updated = decoration.copyWith(updatedAt: now);
    await _db
        .into(_db.shelfDecorationsTable)
        .insertOnConflictUpdate(
          ShelfDecorationsTableCompanion.insert(
            id: updated.id,
            shelfId: updated.shelfId,
            category: updated.category,
            itemKey: updated.itemKey,
            positionFraction: Value(updated.positionFraction),
            scale: Value(updated.scale),
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('decoration', updated.id, 'upsert');
    await reloadAll();
  }

  Future<void> deleteDecoration(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.shelfDecorationsTable,
    )..where((t) => t.id.equals(id))).write(
      ShelfDecorationsTableCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await _enqueueSync('decoration', id, 'delete');
    await reloadAll();
  }

  // --- Citas, Notas, Compras, Series, Metas ---

  Future<void> upsertQuoteNote(QuoteNote item) async {
    final now = DateTime.now().toUtc();
    final updated = item.copyWith(updatedAt: now);
    await _db
        .into(_db.quoteNotesTable)
        .insertOnConflictUpdate(
          QuoteNotesTableCompanion.insert(
            id: updated.id,
            bookId: updated.bookId,
            content: updated.content,
            pageNumber: Value(updated.pageNumber),
            chapterIndex: Value(updated.chapterIndex),
            kind: Value(updated.kind.code),
            isFavorite: Value(updated.isFavorite),
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('quote', updated.id, 'upsert');
    await reloadAll();
  }

  Future<void> deleteQuoteNote(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.quoteNotesTable,
    )..where((t) => t.id.equals(id))).write(
      QuoteNotesTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await _enqueueSync('quote', id, 'delete');
    await reloadAll();
  }

  Future<void> upsertBookmark(EbookBookmark item) async {
    final now = DateTime.now().toUtc();
    final updated = item.copyWith(updatedAt: now);
    await _db
        .into(_db.ebookBookmarksTable)
        .insertOnConflictUpdate(
          EbookBookmarksTableCompanion.insert(
            id: updated.id,
            bookId: updated.bookId,
            chapterIndex: updated.chapterIndex,
            scrollFraction: Value(updated.scrollFraction),
            label: Value(updated.label),
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('bookmark', updated.id, 'upsert');
    await reloadAll();
  }

  Future<void> deleteBookmark(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.ebookBookmarksTable,
    )..where((t) => t.id.equals(id))).write(
      EbookBookmarksTableCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await _enqueueSync('bookmark', id, 'delete');
    await reloadAll();
  }

  Future<void> upsertPurchase(PurchaseRecord item) async {
    final now = DateTime.now().toUtc();
    final updated = item.copyWith(updatedAt: now);
    await _db
        .into(_db.purchaseRecordsTable)
        .insertOnConflictUpdate(
          PurchaseRecordsTableCompanion.insert(
            id: updated.id,
            bookId: updated.bookId,
            kind: Value(updated.kind.code),
            price: Value(updated.price),
            currency: Value(updated.currency),
            storeOrPerson: Value(updated.storeOrPerson),
            date: updated.date,
            notes: Value(updated.notes),
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('purchase', updated.id, 'upsert');
    await reloadAll();
  }

  Future<void> setSeriesTotalCount(String seriesKey, int? total) async {
    final updated = Map<String, int>.of(_seriesTotalCounts);
    if (total == null || total <= 0) {
      updated.remove(seriesKey);
    } else {
      updated[seriesKey] = total;
    }
    _seriesTotalCounts = updated;
    await _db
        .into(_db.appPreferencesTable)
        .insertOnConflictUpdate(
          AppPreferencesTableCompanion.insert(
            key: 'series_total_counts',
            valueJson: jsonEncode(updated),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    notifyListeners();
  }

  Future<void> renameSeries(String oldName, String newName) async {
    final cleanNew = newName.trim();
    if (cleanNew.isEmpty || cleanNew == oldName) return;
    final now = DateTime.now().toUtc();
    final existing = _series
        .where(
          (s) => s.name.trim().toLowerCase() == oldName.trim().toLowerCase(),
        )
        .firstOrNull;
    if (existing != null) {
      await upsertSeries(
        BookSeries(
          id: existing.id,
          name: cleanNew,
          description: existing.description,
          updatedAt: now,
        ),
      );
    }
    final matchingBooks = _books
        .where(
          (b) =>
              (b.seriesName ?? '').trim().toLowerCase() ==
              oldName.trim().toLowerCase(),
        )
        .toList();
    for (final book in matchingBooks) {
      await upsertBook(book.copyWith(seriesName: cleanNew), cacheCover: false);
    }
    final oldTotal = _seriesTotalCounts[oldName.trim().toLowerCase()];
    if (oldTotal != null) {
      await setSeriesTotalCount(oldName.trim().toLowerCase(), null);
      await setSeriesTotalCount(cleanNew.toLowerCase(), oldTotal);
    }
  }

  Future<void> upsertSeries(BookSeries item) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.seriesTable)
        .insertOnConflictUpdate(
          SeriesTableCompanion.insert(
            id: item.id,
            name: item.name,
            description: Value(item.description),
            updatedAt: now,
            deletedAt: Value(item.deletedAt),
          ),
        );
    await _enqueueSync('series', item.id, 'upsert');
    await reloadAll();
  }

  Future<void> upsertGoal(ReadingGoal goal) async {
    final now = DateTime.now().toUtc();
    final updated = goal.copyWith(updatedAt: now);
    await _db
        .into(_db.readingGoalsTable)
        .insertOnConflictUpdate(
          ReadingGoalsTableCompanion.insert(
            id: updated.id,
            title: Value(updated.title),
            metric: Value(updated.metric.code),
            activityFilter: Value(updated.activityFilter.code),
            periodType: Value(updated.periodType.code),
            startDate: updated.startDate,
            endDate: updated.endDate,
            targetAmount: updated.targetAmount,
            ringColorHex: Value(updated.ringColorHex),
            isPinnedToProfile: Value(updated.isPinnedToProfile),
            selectedBookIdsJson: Value(jsonEncode(updated.selectedBookIds)),
            personalNote: Value(updated.personalNote),
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            deletedAt: Value(updated.deletedAt),
          ),
        );
    await _enqueueSync('goal', updated.id, 'upsert');
    await reloadAll();
  }

  Future<void> deleteGoal(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.readingGoalsTable,
    )..where((t) => t.id.equals(id))).write(
      ReadingGoalsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await _enqueueSync('goal', id, 'delete');
    await reloadAll();
  }

  // --- Búsquedas recientes y Géneros ---

  Future<void> addRecentSearch(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    await _db
        .into(_db.recentSearchesTable)
        .insertOnConflictUpdate(
          RecentSearchesTableCompanion.insert(
            query: clean,
            searchedAt: DateTime.now().toUtc(),
          ),
        );
    await reloadAll();
  }

  Future<void> clearRecentSearches() async {
    await _db.delete(_db.recentSearchesTable).go();
    await reloadAll();
  }

  Future<void> addCustomGenre(String name) async {
    final normalized = ReadlogCatalogs.normalizeGenreName(name);
    if (normalized.isEmpty ||
        _genresCatalog.any(
          (genre) => genre.toLowerCase() == normalized.toLowerCase(),
        )) {
      return;
    }
    final allRows = await _db.select(_db.genresTable).get();
    final existing = allRows.where(
      (row) => row.name.toLowerCase() == normalized.toLowerCase(),
    );
    final prior = existing.isEmpty ? null : existing.first;
    final id = prior?.id ?? _uuid.v4();
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.genresTable)
        .insertOnConflictUpdate(
          GenresTableCompanion.insert(
            id: id,
            name: normalized,
            sortOrder: Value(prior?.sortOrder ?? _genresCatalog.length),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        );
    await _enqueueSync('genre', id, 'upsert');
    await reloadAll();
  }

  Future<void> renameGenre(String oldName, String newName) async {
    final oldClean = ReadlogCatalogs.normalizeGenreName(oldName);
    final newClean = ReadlogCatalogs.normalizeGenreName(newName);
    if (oldClean.isEmpty || newClean.isEmpty) {
      throw const FormatException('Genre name is empty');
    }
    if (oldClean.toLowerCase() == newClean.toLowerCase()) return;

    await batchUpdateBooks(
      _books
          .where((book) => book.genres.contains(oldClean))
          .map((book) => book.id)
          .toList(),
      (book) => book.copyWith(
        genres: {
          ...book.genres.where((genre) => genre != oldClean),
          newClean,
        }.toList(),
      ),
    );

    final rows = await _db.select(_db.genresTable).get();
    final oldRow = rows.where(
      (row) =>
          row.deletedAt == null &&
          row.name.toLowerCase() == oldClean.toLowerCase(),
    );
    final newRow = rows.where(
      (row) =>
          row.deletedAt == null &&
          row.name.toLowerCase() == newClean.toLowerCase(),
    );
    final source = oldRow.isEmpty ? null : oldRow.first;
    final target = newRow.isEmpty ? null : newRow.first;
    final now = DateTime.now().toUtc();
    if (source != null && target == null) {
      await (_db.update(
        _db.genresTable,
      )..where((row) => row.id.equals(source.id))).write(
        GenresTableCompanion(name: Value(newClean), updatedAt: Value(now)),
      );
      await _enqueueSync('genre', source.id, 'upsert');
    } else if (source != null) {
      await (_db.update(
        _db.genresTable,
      )..where((row) => row.id.equals(source.id))).write(
        GenresTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await _enqueueSync('genre', source.id, 'delete');
    } else if (target == null) {
      await addCustomGenre(newClean);
    }
    await reloadAll();
  }

  Future<void> deleteGenre(String name) async {
    final cleanName = ReadlogCatalogs.normalizeGenreName(name);
    await batchUpdateBooks(
      _books
          .where((book) => book.genres.contains(cleanName))
          .map((book) => book.id)
          .toList(),
      (book) => book.copyWith(
        genres: book.genres.where((genre) => genre != cleanName).toList(),
      ),
    );
    final now = DateTime.now().toUtc();
    final rows = await _db.select(_db.genresTable).get();
    for (final row in rows.where(
      (row) =>
          row.deletedAt == null &&
          row.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      await (_db.update(
        _db.genresTable,
      )..where((item) => item.id.equals(row.id))).write(
        GenresTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await _enqueueSync('genre', row.id, 'delete');
    }
    await reloadAll();
  }

  Future<void> reorderGenres(List<String> orderedNames) async {
    final now = DateTime.now().toUtc();
    final rows = await _db.select(_db.genresTable).get();
    final rowByName = {
      for (final row in rows.where((r) => r.deletedAt == null))
        row.name.toLowerCase(): row,
    };
    for (var i = 0; i < orderedNames.length; i++) {
      final row = rowByName[orderedNames[i].toLowerCase()];
      if (row != null) {
        await (_db.update(
          _db.genresTable,
        )..where((t) => t.id.equals(row.id))).write(
          GenresTableCompanion(sortOrder: Value(i), updatedAt: Value(now)),
        );
        await _enqueueSync('genre', row.id, 'upsert');
      }
    }
    await reloadAll();
  }

  Future<void> reorderTags(List<String> orderedNames) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.appPreferencesTable)
        .insertOnConflictUpdate(
          AppPreferencesTableCompanion.insert(
            key: 'tags_order',
            valueJson: jsonEncode(orderedNames),
            updatedAt: now,
          ),
        );
    await reloadAll();
  }

  Future<void> addCustomTag(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty ||
        _tagsCatalog.any(
          (tag) => tag.toLowerCase() == cleanName.toLowerCase(),
        )) {
      return;
    }
    final rows = await _db.select(_db.tagsTable).get();
    final existing = rows.where(
      (row) => row.name.toLowerCase() == cleanName.toLowerCase(),
    );
    final prior = existing.isEmpty ? null : existing.first;
    final id = prior?.id ?? _uuid.v4();
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.tagsTable)
        .insertOnConflictUpdate(
          TagsTableCompanion.insert(
            id: id,
            name: cleanName,
            colorHex: Value(prior?.colorHex ?? 0xFF6C8EF5),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        );
    await _enqueueSync('tag', id, 'upsert');
    await reloadAll();
  }

  Future<void> renameTag(String oldName, String newName) async {
    final oldClean = oldName.trim();
    final newClean = newName.trim();
    if (oldClean.isEmpty || newClean.isEmpty) {
      throw const FormatException('Tag name is empty');
    }
    if (oldClean.toLowerCase() == newClean.toLowerCase()) return;

    await addCustomTag(newClean);
    await batchUpdateBooks(
      _books
          .where((book) => book.tags.contains(oldClean))
          .map((book) => book.id)
          .toList(),
      (book) => book.copyWith(
        tags: {...book.tags.where((tag) => tag != oldClean), newClean}.toList(),
      ),
    );
    final rows = await _db.select(_db.tagsTable).get();
    final existing = rows.where(
      (row) =>
          row.deletedAt == null &&
          row.name.toLowerCase() == oldClean.toLowerCase(),
    );
    final now = DateTime.now().toUtc();
    for (final row in existing) {
      await (_db.update(
        _db.tagsTable,
      )..where((item) => item.id.equals(row.id))).write(
        TagsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await _enqueueSync('tag', row.id, 'delete');
    }
    await reloadAll();
  }

  Future<void> deleteTag(String name) async {
    final cleanName = name.trim();
    await batchUpdateBooks(
      _books
          .where((book) => book.tags.contains(cleanName))
          .map((book) => book.id)
          .toList(),
      (book) => book.copyWith(
        tags: book.tags.where((tag) => tag != cleanName).toList(),
      ),
    );
    final rows = await _db.select(_db.tagsTable).get();
    final now = DateTime.now().toUtc();
    for (final row in rows.where(
      (row) =>
          row.deletedAt == null &&
          row.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      await (_db.update(
        _db.tagsTable,
      )..where((item) => item.id.equals(row.id))).write(
        TagsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await _enqueueSync('tag', row.id, 'delete');
    }
    await reloadAll();
  }

  // --- Perfil y Configuración ---

  Future<void> updateProfile(UserProfile next) async {
    _profile = next;
    await _db
        .into(_db.appPreferencesTable)
        .insertOnConflictUpdate(
          AppPreferencesTableCompanion.insert(
            key: 'user_profile',
            valueJson: jsonEncode(next.toJson()),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    await _enqueueSync('profile', 'user_profile', 'upsert');
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    await _db
        .into(_db.appPreferencesTable)
        .insertOnConflictUpdate(
          AppPreferencesTableCompanion.insert(
            key: 'app_settings',
            valueJson: jsonEncode(next.toJson()),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    await _enqueueSync('settings', 'app_settings', 'upsert');
    notifyListeners();
  }

  // --- Sincronización Google Drive ---

  Future<void> connectGoogleDrive({String? desktopClientId}) async {
    _syncState = SyncConnectionState.connecting;
    _syncError = null;
    notifyListeners();
    try {
      if (desktopClientId != null && desktopClientId.trim().isNotEmpty) {
        await _drive.saveDesktopOAuthCredentials(clientId: desktopClientId);
      }
      _driveAccount = await _drive.signIn(
        desktopClientIdOverride: desktopClientId,
      );
      _syncState = SyncConnectionState.idle;
      notifyListeners();
      await syncWithDrive();
    } catch (e) {
      _syncState = SyncConnectionState.error;
      _syncError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> disconnectGoogleDrive() async {
    await _drive.signOut();
    _driveAccount = null;
    _syncState = SyncConnectionState.disconnected;
    _syncError = null;
    notifyListeners();
  }

  Future<void> syncWithDrive() async {
    if (_driveAccount == null || _syncInProgress) return;
    _syncInProgress = true;
    _syncState = SyncConnectionState.syncing;
    _syncError = null;
    notifyListeners();

    try {
      final local = await buildSnapshot(includeDeleted: true);
      final pendingOps = await _db.select(_db.pendingSyncOpsTable).get();
      final remoteSnapshots = await _drive.pullRemoteDeviceSnapshots();
      final ownSnapshots =
          remoteSnapshots
              .where((snapshot) => snapshot.deviceId == local.deviceId)
              .toList()
            ..sort((a, b) => a.exportedAt.compareTo(b.exportedAt));
      final ownSnapshot = ownSnapshots.isEmpty ? null : ownSnapshots.last;

      final SyncSnapshot outgoingOwnSnapshot;
      final bool shouldPushOwnSnapshot;
      if (ownSnapshot == null) {
        outgoingOwnSnapshot = SyncSnapshot(
          schemaVersion: local.schemaVersion,
          exportedAt: local.exportedAt,
          deviceId: local.deviceId,
          profile: local.profile,
          profileUpdatedAt: local.profileUpdatedAt ?? local.exportedAt,
          settings: local.settings,
          settingsUpdatedAt: local.settingsUpdatedAt ?? local.exportedAt,
          shelves: local.shelves,
          books: local.books,
          bookReads: local.bookReads,
          sessions: local.sessions,
          quotes: local.quotes,
          bookmarks: local.bookmarks,
          purchases: local.purchases,
          decorations: local.decorations,
          goals: local.goals,
          series: local.series,
          genres: local.genres,
          tags: local.tags,
        );
        shouldPushOwnSnapshot = true;
      } else if (pendingOps.isNotEmpty) {
        final changes = _snapshotForPendingOps(local, pendingOps);
        outgoingOwnSnapshot = SyncMerger.mergeAll(
          snapshots: [ownSnapshot, changes],
          deviceId: local.deviceId,
        );
        shouldPushOwnSnapshot = true;
      } else {
        outgoingOwnSnapshot = ownSnapshot;
        shouldPushOwnSnapshot = false;
      }

      final snapshotsToMerge =
          remoteSnapshots
              .where((snapshot) => snapshot.deviceId != local.deviceId)
              .toList()
            ..add(outgoingOwnSnapshot);
      final merged = SyncMerger.mergeAll(
        snapshots: snapshotsToMerge,
        deviceId: local.deviceId,
      );
      final capturedOpIds = pendingOps
          .map((operation) => operation.opId)
          .toSet();
      final latestLocal = await buildSnapshot(includeDeleted: true);
      final latestPendingOps = await _db.select(_db.pendingSyncOpsTable).get();
      final concurrentOps = latestPendingOps
          .where((operation) => !capturedOpIds.contains(operation.opId))
          .toList();
      final snapshotsToApply = List<SyncSnapshot>.of(snapshotsToMerge);
      if (concurrentOps.isNotEmpty) {
        snapshotsToApply.add(
          _snapshotForPendingOps(latestLocal, concurrentOps),
        );
      }
      final mergedWithLatestLocal = concurrentOps.isEmpty
          ? merged
          : SyncMerger.mergeAll(
              snapshots: snapshotsToApply,
              deviceId: local.deviceId,
            );
      await applyMergedSnapshot(mergedWithLatestLocal);
      if (shouldPushOwnSnapshot) {
        await _drive.pushDeviceSnapshot(outgoingOwnSnapshot);
        if (pendingOps.isNotEmpty) {
          final processedOpIds = pendingOps.map((operation) => operation.opId);
          await (_db.delete(
            _db.pendingSyncOpsTable,
          )..where((table) => table.opId.isIn(processedOpIds))).go();
        }
      }

      final now = DateTime.now().toUtc();
      _lastSyncAt = now;
      await _db
          .into(_db.appPreferencesTable)
          .insertOnConflictUpdate(
            AppPreferencesTableCompanion.insert(
              key: 'last_sync_at',
              valueJson: jsonEncode(now.toIso8601String()),
              updatedAt: now,
            ),
          );
      _syncState = SyncConnectionState.idle;
      await reloadAll();
      try {
        await _syncDriveMediaFiles();
      } catch (_) {
        // Las imágenes son un extra: no deben marcar la sync como fallida.
      }
      unawaited(restoreMissingCovers());
      final remainingOps = await _db.select(_db.pendingSyncOpsTable).get();
      if (remainingOps.isNotEmpty) _scheduleSync();
    } catch (e) {
      _syncState = SyncConnectionState.offlinePending;
      _syncError = 'No se pudo sincronizar ahora. Tus cambios siguen guardados localmente.';
      notifyListeners();
    } finally {
      _syncInProgress = false;
    }
  }

  SyncSnapshot _snapshotForPendingOps(
    SyncSnapshot snapshot,
    List<PendingSyncOpsTableData> operations,
  ) {
    final idsByType = <String, Set<String>>{};
    const supportedTypes = {
      'book',
      'book_read',
      'session',
      'quote',
      'bookmark',
      'purchase',
      'decoration',
      'goal',
      'series',
      'shelf',
      'genre',
      'tag',
      'profile',
      'settings',
    };
    for (final operation in operations) {
      if (!supportedTypes.contains(operation.entityType) ||
          (operation.action != 'upsert' && operation.action != 'delete')) {
        throw StateError(
          'Operación de sincronización no reconocida: '
          '${operation.entityType}/${operation.action}.',
        );
      }
      idsByType
          .putIfAbsent(operation.entityType, () => {})
          .add(operation.entityId);
    }

    bool contains(String type, String id) =>
        idsByType[type]?.contains(id) ?? false;
    final hasProfile = contains('profile', 'user_profile');
    final hasSettings = contains('settings', 'app_settings');
    return SyncSnapshot(
      schemaVersion: snapshot.schemaVersion,
      exportedAt: DateTime.now().toUtc(),
      deviceId: snapshot.deviceId,
      profile: hasProfile ? snapshot.profile : null,
      profileUpdatedAt: hasProfile ? snapshot.profileUpdatedAt : null,
      settings: hasSettings ? snapshot.settings : null,
      settingsUpdatedAt: hasSettings ? snapshot.settingsUpdatedAt : null,
      shelves: snapshot.shelves
          .where((item) => contains('shelf', item.id))
          .toList(),
      books: snapshot.books.where((item) => contains('book', item.id)).toList(),
      bookReads: snapshot.bookReads
          .where((item) => contains('book_read', item.id))
          .toList(),
      sessions: snapshot.sessions
          .where((item) => contains('session', item.id))
          .toList(),
      quotes: snapshot.quotes
          .where((item) => contains('quote', item.id))
          .toList(),
      bookmarks: snapshot.bookmarks
          .where((item) => contains('bookmark', item.id))
          .toList(),
      purchases: snapshot.purchases
          .where((item) => contains('purchase', item.id))
          .toList(),
      decorations: snapshot.decorations
          .where((item) => contains('decoration', item.id))
          .toList(),
      goals: snapshot.goals.where((item) => contains('goal', item.id)).toList(),
      series: snapshot.series
          .where((item) => contains('series', item.id))
          .toList(),
      genres: snapshot.genres
          .where((item) => contains('genre', item.id))
          .toList(),
      tags: snapshot.tags.where((item) => contains('tag', item.id)).toList(),
    );
  }

  void _scheduleSync() {
    _pushDebounce?.cancel();
    _pushDebounce = Timer(const Duration(seconds: 3), () {
      unawaited(syncWithDrive());
    });
  }

  Future<SyncSnapshot> buildSnapshot({bool includeDeleted = true}) async {
    final devicePref = await (_db.select(
      _db.appPreferencesTable,
    )..where((t) => t.key.equals('device_id'))).getSingleOrNull();
    final deviceId = devicePref != null
        ? jsonDecode(devicePref.valueJson) as String
        : 'local';
    final profilePref = await (_db.select(
      _db.appPreferencesTable,
    )..where((t) => t.key.equals('user_profile'))).getSingleOrNull();
    final settingsPref = await (_db.select(
      _db.appPreferencesTable,
    )..where((t) => t.key.equals('app_settings'))).getSingleOrNull();

    final allShelves = await _db.select(_db.shelvesTable).get();
    final allBooks = await _db.select(_db.booksTable).get();
    final allReads = await _db.select(_db.bookReadsTable).get();
    final allSessions = await _db.select(_db.readingSessionsTable).get();
    final allQuotes = await _db.select(_db.quoteNotesTable).get();
    final allBookmarks = await _db.select(_db.ebookBookmarksTable).get();
    final allPurchases = await _db.select(_db.purchaseRecordsTable).get();
    final allDecos = await _db.select(_db.shelfDecorationsTable).get();
    final allGoals = await _db.select(_db.readingGoalsTable).get();
    final allSeries = await _db.select(_db.seriesTable).get();
    final allGenres = await _db.select(_db.genresTable).get();
    final allTags = await _db.select(_db.tagsTable).get();

    return SyncSnapshot(
      exportedAt: DateTime.now().toUtc(),
      deviceId: deviceId,
      profile: _profile,
      profileUpdatedAt: profilePref?.updatedAt,
      settings: _settings,
      settingsUpdatedAt: settingsPref?.updatedAt,
      shelves: allShelves
          .map(_db.shelfFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      books: allBooks
          .map(_db.bookFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      bookReads: allReads
          .map(_db.bookReadFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      sessions: allSessions
          .map(_db.sessionFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      quotes: allQuotes
          .map(_db.quoteNoteFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      bookmarks: allBookmarks
          .map(_db.bookmarkFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      purchases: allPurchases
          .map(_db.purchaseFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      decorations: allDecos
          .map(_db.decorationFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      goals: allGoals
          .map(_db.goalFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      series: allSeries
          .map(_db.seriesFromRow)
          .where((e) => includeDeleted || e.deletedAt == null)
          .toList(),
      genres: allGenres
          .map(
            (row) => CatalogGenreEntry(
              id: row.id,
              name: row.name,
              sortOrder: row.sortOrder,
              updatedAt: row.updatedAt,
              deletedAt: row.deletedAt,
            ),
          )
          .where((entry) => includeDeleted || entry.deletedAt == null)
          .toList(),
      tags: allTags
          .map(
            (row) => CatalogTagEntry(
              id: row.id,
              name: row.name,
              colorHex: row.colorHex,
              updatedAt: row.updatedAt,
              deletedAt: row.deletedAt,
            ),
          )
          .where((entry) => includeDeleted || entry.deletedAt == null)
          .toList(),
    );
  }

  Future<void> applyMergedSnapshot(SyncSnapshot snapshot) async {
    await _db.transaction(() async {
      for (final s in snapshot.shelves) {
        await _db
            .into(_db.shelvesTable)
            .insertOnConflictUpdate(
              ShelvesTableCompanion.insert(
                id: s.id,
                name: s.name,
                slug: s.slug.code,
                iconKey: Value(s.iconKey),
                colorHex: Value(s.colorHex),
                shelfBoardColorHex: Value(s.shelfBoardColorHex),
                sortOrder: Value(s.sortOrder),
                isVisibleWhenEmpty: Value(s.isVisibleWhenEmpty),
                isHidden: Value(s.isHidden),
                isSystem: Value(s.isSystem),
                preferredSortCode: Value(s.preferredSortCode),
                updatedAt: s.updatedAt,
                deletedAt: Value(s.deletedAt),
              ),
            );
      }
      for (final b in snapshot.books) {
        await _db
            .into(_db.booksTable)
            .insertOnConflictUpdate(
              BooksTableCompanion.insert(
                id: b.id,
                title: b.title,
                subtitle: Value(b.subtitle),
                authorsJson: Value(jsonEncode(b.authors)),
                isbn10: Value(b.isbn10),
                isbn13: Value(b.isbn13),
                publisher: Value(b.publisher),
                publishedDate: Value(b.publishedDate),
                pageCount: Value(b.pageCount),
                chaptersTotal: Value(b.chaptersTotal),
                languageCode: Value(b.languageCode),
                description: Value(b.description),
                review: Value(b.review),
                coverUrl: Value(b.coverUrl),
                localCoverPath: Value(b.localCoverPath),
                localSpinePath: Value(b.localSpinePath),
                spineColorHex: Value(b.spineColorHex),
                formatCode: Value(b.format.code),
                seriesId: Value(b.seriesId),
                seriesName: Value(b.seriesName),
                seriesIndex: Value(b.seriesIndex),
                rating: Value(b.rating),
                averageExternalRating: Value(b.averageExternalRating),
                isFavorite: Value(b.isFavorite),
                isPrivate: Value(b.isPrivate),
                shelfId: b.shelfId,
                manualOrder: Value(b.manualOrder),
                stackGroupId: Value(b.stackGroupId),
                currentPage: Value(b.currentPage),
                currentDurationMinutes: Value(b.currentDurationMinutes),
                startedAt: Value(b.startedAt),
                finishedAt: Value(b.finishedAt),
                lastReadAt: Value(b.lastReadAt),
                genresJson: Value(jsonEncode(b.genres)),
                tagsJson: Value(jsonEncode(b.tags)),
                createdAt: b.createdAt,
                updatedAt: b.updatedAt,
                deletedAt: Value(b.deletedAt),
              ),
            );
      }
      for (final read in snapshot.bookReads) {
        await _db
            .into(_db.bookReadsTable)
            .insertOnConflictUpdate(
              BookReadsTableCompanion.insert(
                id: read.id,
                bookId: read.bookId,
                readNumber: read.readNumber,
                status: read.status,
                startedAt: Value(read.startedAt),
                finishedAt: Value(read.finishedAt),
                updatedAt: read.updatedAt,
                deletedAt: Value(read.deletedAt),
              ),
            );
      }
      for (final s in snapshot.sessions) {
        await _db
            .into(_db.readingSessionsTable)
            .insertOnConflictUpdate(
              ReadingSessionsTableCompanion.insert(
                id: s.id,
                bookId: s.bookId,
                bookReadId: Value(s.bookReadId),
                startedAt: s.startedAt,
                endedAt: Value(s.endedAt),
                durationMinutes: Value(s.durationMinutes),
                pagesRead: Value(s.pagesRead),
                chaptersRead: Value(s.chaptersRead),
                startPage: Value(s.startPage),
                endPage: Value(s.endPage),
                isListening: Value(s.isListening),
                note: Value(s.note),
                updatedAt: s.updatedAt,
                deletedAt: Value(s.deletedAt),
              ),
            );
      }
      for (final q in snapshot.quotes) {
        await _db
            .into(_db.quoteNotesTable)
            .insertOnConflictUpdate(
              QuoteNotesTableCompanion.insert(
                id: q.id,
                bookId: q.bookId,
                content: q.content,
                pageNumber: Value(q.pageNumber),
                chapterIndex: Value(q.chapterIndex),
                kind: Value(q.kind.code),
                isFavorite: Value(q.isFavorite),
                createdAt: q.createdAt,
                updatedAt: q.updatedAt,
                deletedAt: Value(q.deletedAt),
              ),
            );
      }
      for (final b in snapshot.bookmarks) {
        await _db
            .into(_db.ebookBookmarksTable)
            .insertOnConflictUpdate(
              EbookBookmarksTableCompanion.insert(
                id: b.id,
                bookId: b.bookId,
                chapterIndex: b.chapterIndex,
                scrollFraction: Value(b.scrollFraction),
                label: Value(b.label),
                createdAt: b.createdAt,
                updatedAt: b.updatedAt,
                deletedAt: Value(b.deletedAt),
              ),
            );
      }
      for (final p in snapshot.purchases) {
        await _db
            .into(_db.purchaseRecordsTable)
            .insertOnConflictUpdate(
              PurchaseRecordsTableCompanion.insert(
                id: p.id,
                bookId: p.bookId,
                kind: Value(p.kind.code),
                price: Value(p.price),
                currency: Value(p.currency),
                storeOrPerson: Value(p.storeOrPerson),
                date: p.date,
                notes: Value(p.notes),
                updatedAt: p.updatedAt,
                deletedAt: Value(p.deletedAt),
              ),
            );
      }
      for (final d in snapshot.decorations) {
        await _db
            .into(_db.shelfDecorationsTable)
            .insertOnConflictUpdate(
              ShelfDecorationsTableCompanion.insert(
                id: d.id,
                shelfId: d.shelfId,
                category: d.category,
                itemKey: d.itemKey,
                positionFraction: Value(d.positionFraction),
                scale: Value(d.scale),
                updatedAt: d.updatedAt,
                deletedAt: Value(d.deletedAt),
              ),
            );
      }
      for (final g in snapshot.goals) {
        await _db
            .into(_db.readingGoalsTable)
            .insertOnConflictUpdate(
              ReadingGoalsTableCompanion.insert(
                id: g.id,
                title: Value(g.title),
                metric: Value(g.metric.code),
                activityFilter: Value(g.activityFilter.code),
                periodType: Value(g.periodType.code),
                startDate: g.startDate,
                endDate: g.endDate,
                targetAmount: g.targetAmount,
                ringColorHex: Value(g.ringColorHex),
                isPinnedToProfile: Value(g.isPinnedToProfile),
                selectedBookIdsJson: Value(jsonEncode(g.selectedBookIds)),
                personalNote: Value(g.personalNote),
                createdAt: g.createdAt,
                updatedAt: g.updatedAt,
                deletedAt: Value(g.deletedAt),
              ),
            );
      }
      for (final series in snapshot.series) {
        await _db
            .into(_db.seriesTable)
            .insertOnConflictUpdate(
              SeriesTableCompanion.insert(
                id: series.id,
                name: series.name,
                description: Value(series.description),
                updatedAt: series.updatedAt,
                deletedAt: Value(series.deletedAt),
              ),
            );
      }
      for (final genre in snapshot.genres) {
        await _db
            .into(_db.genresTable)
            .insertOnConflictUpdate(
              GenresTableCompanion.insert(
                id: genre.id,
                name: genre.name,
                sortOrder: Value(genre.sortOrder),
                updatedAt: genre.updatedAt,
                deletedAt: Value(genre.deletedAt),
              ),
            );
      }
      for (final tag in snapshot.tags) {
        await _db
            .into(_db.tagsTable)
            .insertOnConflictUpdate(
              TagsTableCompanion.insert(
                id: tag.id,
                name: tag.name,
                colorHex: Value(tag.colorHex),
                updatedAt: tag.updatedAt,
                deletedAt: Value(tag.deletedAt),
              ),
            );
      }
      if (snapshot.profile != null) {
        _profile = snapshot.profile!;
        await _db
            .into(_db.appPreferencesTable)
            .insertOnConflictUpdate(
              AppPreferencesTableCompanion.insert(
                key: 'user_profile',
                valueJson: jsonEncode(_profile.toJson()),
                updatedAt: snapshot.profileUpdatedAt ?? DateTime.now().toUtc(),
              ),
            );
      }
      if (snapshot.settings != null) {
        _settings = snapshot.settings!;
        await _db
            .into(_db.appPreferencesTable)
            .insertOnConflictUpdate(
              AppPreferencesTableCompanion.insert(
                key: 'app_settings',
                valueJson: jsonEncode(_settings.toJson()),
                updatedAt: snapshot.settingsUpdatedAt ?? DateTime.now().toUtc(),
              ),
            );
      }
    });
  }

  Future<void> importBackup({
    required SyncSnapshot snapshot,
    required List<BackupMediaAsset> mediaAssets,
  }) async {
    final current = await buildSnapshot(includeDeleted: true);
    final assetsByKey = {
      for (final asset in mediaAssets) '${asset.bookId}:${asset.kind}': asset,
    };
    final currentBooksById = {for (final book in current.books) book.id: book};
    final importedBooks = <Book>[];

    Future<String?> restoreImage(
      BackupMediaAsset? asset,
      String? currentPath,
      String kind,
    ) async {
      if (asset == null) return null;
      if (currentPath != null) {
        final currentFile = File(currentPath);
        if (await currentFile.exists() &&
            listEquals(await currentFile.readAsBytes(), asset.bytes)) {
          return currentPath;
        }
      }
      return _covers.persistBackupImage(
        asset.bytes,
        kind: kind,
        extension: asset.extension,
      );
    }

    for (final book in snapshot.books) {
      final currentBook = currentBooksById[book.id];
      final cover = await restoreImage(
        assetsByKey['${book.id}:cover'],
        currentBook?.localCoverPath,
        'cover',
      );
      final spine = await restoreImage(
        assetsByKey['${book.id}:spine'],
        currentBook?.localSpinePath,
        'spine',
      );
      importedBooks.add(
        book.copyWith(
          localCoverPath: cover,
          clearLocalCoverPath: cover == null,
          localSpinePath: spine,
          clearLocalSpinePath: spine == null,
        ),
      );
    }

    final mediaRestoredSnapshot = SyncSnapshot(
      schemaVersion: snapshot.schemaVersion,
      exportedAt: snapshot.exportedAt,
      deviceId: snapshot.deviceId,
      profile: snapshot.profile,
      profileUpdatedAt: snapshot.profileUpdatedAt,
      settings: snapshot.settings,
      settingsUpdatedAt: snapshot.settingsUpdatedAt,
      shelves: snapshot.shelves,
      books: importedBooks,
      bookReads: snapshot.bookReads,
      sessions: snapshot.sessions,
      quotes: snapshot.quotes,
      bookmarks: snapshot.bookmarks,
      purchases: snapshot.purchases,
      decorations: snapshot.decorations,
      goals: snapshot.goals,
      series: snapshot.series,
      genres: snapshot.genres,
      tags: snapshot.tags,
    );
    List<T> mergeBackupEntities<T>(
      List<T> currentItems,
      List<T> importedItems,
      String Function(T item) idOf,
    ) {
      final entities = {for (final item in currentItems) idOf(item): item};
      for (final item in importedItems) {
        entities[idOf(item)] = item;
      }
      return entities.values.toList();
    }

    final mergedSnapshot = SyncSnapshot(
      schemaVersion: mediaRestoredSnapshot.schemaVersion,
      exportedAt: DateTime.now().toUtc(),
      deviceId: current.deviceId,
      profile: snapshot.profile ?? current.profile,
      profileUpdatedAt: snapshot.profileUpdatedAt ?? current.profileUpdatedAt,
      settings: snapshot.settings ?? current.settings,
      settingsUpdatedAt:
          snapshot.settingsUpdatedAt ?? current.settingsUpdatedAt,
      shelves: mergeBackupEntities(
        current.shelves,
        mediaRestoredSnapshot.shelves,
        (item) => item.id,
      ),
      books: mergeBackupEntities(
        current.books,
        mediaRestoredSnapshot.books,
        (item) => item.id,
      ),
      bookReads: mergeBackupEntities(
        current.bookReads,
        mediaRestoredSnapshot.bookReads,
        (item) => item.id,
      ),
      sessions: mergeBackupEntities(
        current.sessions,
        mediaRestoredSnapshot.sessions,
        (item) => item.id,
      ),
      quotes: mergeBackupEntities(
        current.quotes,
        mediaRestoredSnapshot.quotes,
        (item) => item.id,
      ),
      bookmarks: mergeBackupEntities(
        current.bookmarks,
        mediaRestoredSnapshot.bookmarks,
        (item) => item.id,
      ),
      purchases: mergeBackupEntities(
        current.purchases,
        mediaRestoredSnapshot.purchases,
        (item) => item.id,
      ),
      decorations: mergeBackupEntities(
        current.decorations,
        mediaRestoredSnapshot.decorations,
        (item) => item.id,
      ),
      goals: mergeBackupEntities(
        current.goals,
        mediaRestoredSnapshot.goals,
        (item) => item.id,
      ),
      series: mergeBackupEntities(
        current.series,
        mediaRestoredSnapshot.series,
        (item) => item.id,
      ),
      genres: mergeBackupEntities(
        current.genres,
        mediaRestoredSnapshot.genres,
        (item) => item.id,
      ),
      tags: mergeBackupEntities(
        current.tags,
        mediaRestoredSnapshot.tags,
        (item) => item.id,
      ),
    );
    await applyMergedSnapshot(mergedSnapshot);
    for (final entity in snapshot.books) {
      await _enqueueSync('book', entity.id, 'upsert');
    }
    for (final entity in snapshot.shelves) {
      await _enqueueSync('shelf', entity.id, 'upsert');
    }
    for (final entity in snapshot.bookReads) {
      await _enqueueSync('book_read', entity.id, 'upsert');
    }
    for (final entity in snapshot.sessions) {
      await _enqueueSync('session', entity.id, 'upsert');
    }
    for (final entity in snapshot.quotes) {
      await _enqueueSync('quote', entity.id, 'upsert');
    }
    for (final entity in snapshot.bookmarks) {
      await _enqueueSync('bookmark', entity.id, 'upsert');
    }
    for (final entity in snapshot.purchases) {
      await _enqueueSync('purchase', entity.id, 'upsert');
    }
    for (final entity in snapshot.decorations) {
      await _enqueueSync('decoration', entity.id, 'upsert');
    }
    for (final entity in snapshot.goals) {
      await _enqueueSync('goal', entity.id, 'upsert');
    }
    for (final entity in snapshot.series) {
      await _enqueueSync('series', entity.id, 'upsert');
    }
    for (final entity in snapshot.genres) {
      await _enqueueSync('genre', entity.id, 'upsert');
    }
    for (final entity in snapshot.tags) {
      await _enqueueSync('tag', entity.id, 'upsert');
    }
    if (snapshot.profile != null) {
      await _enqueueSync('profile', 'user_profile', 'upsert');
    }
    if (snapshot.settings != null) {
      await _enqueueSync('settings', 'app_settings', 'upsert');
    }
    await reloadAll();
  }

  /// Borra todos los datos locales y restaura estantes, géneros y ajustes por
  /// defecto. Si [deleteDriveCopy] es verdadero, borra antes la copia de
  /// `appDataFolder`. Si Drive sigue conectado y su copia no se borró, cierra la
  /// sesión de Drive para que la próxima sincronización no restaure los datos.
  /// Devuelve el error de Drive si no se pudo borrar la copia (los datos locales
  /// se borran igualmente) o `null` si todo salió bien.
  Future<Object?> deleteAllData({bool deleteDriveCopy = false}) async {
    Object? driveError;
    var driveCopyDeleted = false;
    if (deleteDriveCopy && _driveAccount != null) {
      try {
        await _drive.deleteAllUserFiles();
        driveCopyDeleted = true;
      } catch (error) {
        driveError = error;
      }
    }

    await _db.wipeAllData();
    try {
      await _covers.deleteAllFiles();
    } catch (_) {
      // Las imágenes son un extra: no deben impedir el borrado de la base.
    }
    _profile = const UserProfile();
    _settings = const AppSettings();
    _lastSyncAt = null;

    if (_driveAccount != null && !driveCopyDeleted) {
      await disconnectGoogleDrive();
    }
    await reloadAll();
    return driveError;
  }

  Future<void> _enqueueSync(
    String entityType,
    String entityId,
    String action,
  ) async {
    await _db
        .into(_db.pendingSyncOpsTable)
        .insert(
          PendingSyncOpsTableCompanion.insert(
            opId: _uuid.v4(),
            entityType: entityType,
            entityId: entityId,
            action: action,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    if (_driveAccount != null) {
      _pushDebounce?.cancel();
      _pushDebounce = Timer(const Duration(seconds: 3), () {
        unawaited(syncWithDrive());
      });
    }
  }

  @override
  void dispose() {
    _pushDebounce?.cancel();
    super.dispose();
  }
}
