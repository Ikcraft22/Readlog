import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/catalogs.dart';
import '../../domain/models/book.dart';
import '../../domain/models/goal_and_profile.dart';
import '../../domain/models/reading_activity.dart';
import '../../domain/models/shelf.dart';

part 'app_database.g.dart';

const _systemShelfIds = {
  'reading': 'shelf_reading',
  'to_read': 'shelf_to_read',
  'wishlist': 'shelf_wishlist',
  'finished': 'shelf_finished',
  'abandoned': 'shelf_abandoned',
};

class ShelvesTable extends Table {
  @override
  String get tableName => 'shelves';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get slug => text()();
  TextColumn get iconKey =>
      text().withDefault(const Constant('auto_stories'))();
  IntColumn get colorHex => integer().withDefault(const Constant(0xFF6C8EF5))();
  IntColumn get shelfBoardColorHex =>
      integer().withDefault(const Constant(0xFF3E2C22))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isVisibleWhenEmpty =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  TextColumn get preferredSortCode => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SeriesTable extends Table {
  @override
  String get tableName => 'series';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class BooksTable extends Table {
  @override
  String get tableName => 'books';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().nullable()();
  TextColumn get authorsJson => text().withDefault(const Constant('[]'))();
  TextColumn get isbn10 => text().nullable()();
  TextColumn get isbn13 => text().nullable()();
  TextColumn get publisher => text().nullable()();
  TextColumn get publishedDate => text().nullable()();
  IntColumn get pageCount => integer().nullable()();
  IntColumn get chaptersTotal => integer().nullable()();
  TextColumn get languageCode => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get review => text().nullable()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get localCoverPath => text().nullable()();
  TextColumn get localSpinePath => text().nullable()();
  IntColumn get spineColorHex => integer().nullable()();
  TextColumn get formatCode =>
      text().withDefault(const Constant('paperback'))();
  TextColumn get seriesId => text().nullable()();
  TextColumn get seriesName => text().nullable()();
  RealColumn get seriesIndex => real().nullable()();
  RealColumn get rating => real().nullable()();
  RealColumn get averageExternalRating => real().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();
  TextColumn get shelfId => text()();
  IntColumn get manualOrder => integer().withDefault(const Constant(0))();
  TextColumn get stackGroupId => text().nullable()();
  IntColumn get currentPage => integer().withDefault(const Constant(0))();
  IntColumn get currentDurationMinutes =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  DateTimeColumn get lastReadAt => dateTime().nullable()();
  TextColumn get ebookPath => text().nullable()();
  TextColumn get pdfPath => text().nullable()();
  IntColumn get ebookChapterIndex => integer().nullable()();
  TextColumn get ebookPositionCfi => text().nullable()();
  TextColumn get ebookReaderPrefsJson => text().nullable()();
  TextColumn get genresJson => text().withDefault(const Constant('[]'))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class BookReadsTable extends Table {
  @override
  String get tableName => 'book_reads';

  TextColumn get id => text()();
  TextColumn get bookId => text()();
  IntColumn get readNumber => integer()();
  TextColumn get status => text()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ReadingSessionsTable extends Table {
  @override
  String get tableName => 'reading_sessions';

  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get bookReadId => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(0))();
  IntColumn get pagesRead => integer().withDefault(const Constant(0))();
  IntColumn get chaptersRead => integer().withDefault(const Constant(0))();
  IntColumn get startPage => integer().nullable()();
  IntColumn get endPage => integer().nullable()();
  BoolColumn get isListening => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class QuoteNotesTable extends Table {
  @override
  String get tableName => 'quote_notes';

  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get content => text()();
  IntColumn get pageNumber => integer().nullable()();
  TextColumn get kind => text().withDefault(const Constant('quote'))();
  IntColumn get chapterIndex => integer().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class EbookBookmarksTable extends Table {
  @override
  String get tableName => 'ebook_bookmarks';

  TextColumn get id => text()();
  TextColumn get bookId => text()();
  IntColumn get chapterIndex => integer()();
  RealColumn get scrollFraction => real().withDefault(const Constant(0))();
  TextColumn get label => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PurchaseRecordsTable extends Table {
  @override
  String get tableName => 'purchase_records';

  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get kind => text().withDefault(const Constant('purchase'))();
  RealColumn get price => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('COP'))();
  TextColumn get storeOrPerson => text().nullable()();
  DateTimeColumn get date => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ShelfDecorationsTable extends Table {
  @override
  String get tableName => 'shelf_decorations';

  TextColumn get id => text()();
  TextColumn get shelfId => text()();
  TextColumn get category => text()();
  TextColumn get itemKey => text()();
  RealColumn get positionFraction => real().withDefault(const Constant(0.8))();
  RealColumn get scale => real().withDefault(const Constant(1.0))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ReadingGoalsTable extends Table {
  @override
  String get tableName => 'reading_goals';

  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get metric => text().withDefault(const Constant('books'))();
  TextColumn get activityFilter => text().withDefault(const Constant('both'))();
  TextColumn get periodType => text().withDefault(const Constant('yearly'))();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  IntColumn get targetAmount => integer()();
  IntColumn get ringColorHex =>
      integer().withDefault(const Constant(0xFF6C8EF5))();
  BoolColumn get isPinnedToProfile =>
      boolean().withDefault(const Constant(true))();
  TextColumn get selectedBookIdsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get personalNote => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class GenresTable extends Table {
  @override
  String get tableName => 'genres';

  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class TagsTable extends Table {
  @override
  String get tableName => 'tags';

  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get colorHex => integer().withDefault(const Constant(0xFF6C8EF5))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class RecentSearchesTable extends Table {
  @override
  String get tableName => 'recent_searches';

  TextColumn get query => text()();
  DateTimeColumn get searchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {query};
}

class AppPreferencesTable extends Table {
  @override
  String get tableName => 'app_preferences';

  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

class PendingSyncOpsTable extends Table {
  @override
  String get tableName => 'pending_sync_ops';

  TextColumn get opId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()(); // upsert | delete
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {opId};
}

@DriftDatabase(
  tables: [
    ShelvesTable,
    SeriesTable,
    BooksTable,
    BookReadsTable,
    ReadingSessionsTable,
    QuoteNotesTable,
    EbookBookmarksTable,
    PurchaseRecordsTable,
    ShelfDecorationsTable,
    ReadingGoalsTable,
    GenresTable,
    TagsTable,
    RecentSearchesTable,
    AppPreferencesTable,
    PendingSyncOpsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'readlog_db');
  }

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createBooksFts();
      await _seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await _migrateStableCatalogIds();
      if (from < 3) await _createBooksFts();
      if (from < 4) {
        await m.addColumn(booksTable, booksTable.chaptersTotal);
        await m.addColumn(booksTable, booksTable.review);
        await m.addColumn(
          readingSessionsTable,
          readingSessionsTable.chaptersRead,
        );
      }
      if (from < 5) {
        await m.addColumn(booksTable, booksTable.ebookPath);
        await m.addColumn(booksTable, booksTable.ebookChapterIndex);
        await m.addColumn(booksTable, booksTable.ebookPositionCfi);
        await m.addColumn(booksTable, booksTable.ebookReaderPrefsJson);
      }
      if (from < 6) {
        await m.addColumn(quoteNotesTable, quoteNotesTable.chapterIndex);
        await m.createTable(ebookBookmarksTable);
      }
      if (from < 7) {
        await m.addColumn(booksTable, booksTable.pdfPath);
      }
    },
  );

  Future<void> _createBooksFts() async {
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS books_fts USING fts5(
        book_id UNINDEXED,
        title,
        authors,
        isbn10,
        isbn13,
        tokenize = 'unicode61 remove_diacritics 2'
      )
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS books_fts_after_insert
      AFTER INSERT ON books
      WHEN NEW.deleted_at IS NULL
      BEGIN
        INSERT INTO books_fts(book_id, title, authors, isbn10, isbn13)
        VALUES (
          NEW.id,
          NEW.title,
          NEW.authors_json,
          COALESCE(NEW.isbn10, ''),
          COALESCE(NEW.isbn13, '')
        );
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS books_fts_after_update
      AFTER UPDATE OF id, title, authors_json, isbn10, isbn13, deleted_at ON books
      BEGIN
        DELETE FROM books_fts WHERE book_id = OLD.id;
        INSERT INTO books_fts(book_id, title, authors, isbn10, isbn13)
        SELECT
          NEW.id,
          NEW.title,
          NEW.authors_json,
          COALESCE(NEW.isbn10, ''),
          COALESCE(NEW.isbn13, '')
        WHERE NEW.deleted_at IS NULL;
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS books_fts_after_delete
      AFTER DELETE ON books
      BEGIN
        DELETE FROM books_fts WHERE book_id = OLD.id;
      END
    ''');
    await customStatement('''
      DELETE FROM books_fts
    ''');
    await customStatement('''
      INSERT INTO books_fts(book_id, title, authors, isbn10, isbn13)
      SELECT id, title, authors_json, COALESCE(isbn10, ''), COALESCE(isbn13, '')
      FROM books
      WHERE deleted_at IS NULL
    ''');
  }

  Future<Set<String>> searchBookIds(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return {};
    final terms = trimmed
        .split(RegExp(r'\s+'))
        .map((term) => '"${term.replaceAll('"', '""')}"')
        .join(' AND ');
    final rows = await customSelect(
      'SELECT book_id FROM books_fts WHERE books_fts MATCH ?',
      variables: [Variable.withString(terms)],
    ).get();
    return rows.map((row) => row.read<String>('book_id')).toSet();
  }

  /// Borra todas las tablas y vuelve a crear los datos iniciales
  /// (estantes y géneros por defecto). Los disparadores de FTS limpian el índice.
  Future<void> wipeAllData() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
    await _seedDefaults();
  }

  Future<void> _seedDefaults() async {
    final now = DateTime.now().toUtc();
    const defaultShelves = [
      (
        id: 'shelf_reading',
        name: 'Leyendo',
        slug: 'reading',
        icon: 'auto_stories',
        color: 0xFF6C8EF5,
        board: 0xFF3E2C22,
        order: 0,
        visibleEmpty: true,
      ),
      (
        id: 'shelf_to_read',
        name: 'Por Leer',
        slug: 'to_read',
        icon: 'bookmark',
        color: 0xFF4ECDC4,
        board: 0xFF2B2D42,
        order: 1,
        visibleEmpty: true,
      ),
      (
        id: 'shelf_wishlist',
        name: 'Lista de Deseos',
        slug: 'wishlist',
        icon: 'favorite',
        color: 0xFFF28482,
        board: 0xFF3D344C,
        order: 2,
        visibleEmpty: true,
      ),
      (
        id: 'shelf_finished',
        name: 'Terminado',
        slug: 'finished',
        icon: 'check_circle',
        color: 0xFF52B788,
        board: 0xFF344E41,
        order: 3,
        visibleEmpty: true,
      ),
      (
        id: 'shelf_abandoned',
        name: 'Abandonado',
        slug: 'abandoned',
        icon: 'pause_circle',
        color: 0xFF8D99AE,
        board: 0xFF1F2421,
        order: 4,
        visibleEmpty: true,
      ),
    ];

    for (final s in defaultShelves) {
      await into(shelvesTable).insert(
        ShelvesTableCompanion.insert(
          id: s.id,
          name: s.name,
          slug: s.slug,
          iconKey: Value(s.icon),
          colorHex: Value(s.color),
          shelfBoardColorHex: Value(s.board),
          sortOrder: Value(s.order),
          isVisibleWhenEmpty: Value(s.visibleEmpty),
          isSystem: const Value(true),
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    for (var i = 0; i < ReadlogCatalogs.defaultGenres.length; i++) {
      final genreName = ReadlogCatalogs.defaultGenres[i];
      await into(genresTable).insert(
        GenresTableCompanion.insert(
          id: ReadlogCatalogs.defaultGenreId(i),
          name: genreName,
          sortOrder: Value(i),
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    await into(appPreferencesTable).insert(
      AppPreferencesTableCompanion.insert(
        key: 'device_id',
        valueJson: jsonEncode(const Uuid().v4()),
        updatedAt: now,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> _migrateStableCatalogIds() async {
    await transaction(() async {
      final allShelves = await select(shelvesTable).get();
      for (final entry in _systemShelfIds.entries) {
        final matching = allShelves
            .where((row) => row.slug == entry.key && row.isSystem)
            .toList();
        if (matching.isEmpty) continue;

        matching.sort((a, b) {
          final updated = b.updatedAt.compareTo(a.updatedAt);
          if (updated != 0) return updated;
          if (a.id == entry.value) return -1;
          if (b.id == entry.value) return 1;
          return 0;
        });
        final selected = matching.first;
        await into(shelvesTable).insertOnConflictUpdate(
          ShelvesTableCompanion.insert(
            id: entry.value,
            name: selected.name,
            slug: selected.slug,
            iconKey: Value(selected.iconKey),
            colorHex: Value(selected.colorHex),
            shelfBoardColorHex: Value(selected.shelfBoardColorHex),
            sortOrder: Value(selected.sortOrder),
            isVisibleWhenEmpty: Value(selected.isVisibleWhenEmpty),
            isHidden: Value(selected.isHidden),
            isSystem: const Value(true),
            preferredSortCode: Value(selected.preferredSortCode),
            updatedAt: selected.updatedAt,
            deletedAt: Value(selected.deletedAt),
          ),
        );

        for (final duplicate in matching.where(
          (row) => row.id != entry.value,
        )) {
          await (update(booksTable)
                ..where((row) => row.shelfId.equals(duplicate.id)))
              .write(BooksTableCompanion(shelfId: Value(entry.value)));
          await (update(
            shelfDecorationsTable,
          )..where((row) => row.shelfId.equals(duplicate.id))).write(
            ShelfDecorationsTableCompanion(shelfId: Value(entry.value)),
          );
          await (update(pendingSyncOpsTable)..where(
                (row) =>
                    row.entityType.equals('shelf') &
                    row.entityId.equals(duplicate.id),
              ))
              .write(
                PendingSyncOpsTableCompanion(entityId: Value(entry.value)),
              );
          await (delete(
            shelvesTable,
          )..where((row) => row.id.equals(duplicate.id))).go();
        }
      }

      final allGenres = await select(genresTable).get();
      for (
        var index = 0;
        index < ReadlogCatalogs.defaultGenres.length;
        index++
      ) {
        final name = ReadlogCatalogs.defaultGenres[index];
        final canonicalId = ReadlogCatalogs.defaultGenreId(index);
        final matching = allGenres
            .where(
              (row) =>
                  ReadlogCatalogs.normalizeGenreName(row.name).toLowerCase() ==
                  name.toLowerCase(),
            )
            .toList();
        if (matching.isEmpty) continue;

        matching.sort((a, b) {
          final updated = b.updatedAt.compareTo(a.updatedAt);
          if (updated != 0) return updated;
          if (a.id == canonicalId) return -1;
          if (b.id == canonicalId) return 1;
          return 0;
        });
        final selected = matching.first;
        await into(genresTable).insertOnConflictUpdate(
          GenresTableCompanion.insert(
            id: canonicalId,
            name: name,
            sortOrder: Value(index),
            updatedAt: selected.updatedAt,
            deletedAt: Value(selected.deletedAt),
          ),
        );
        for (final duplicate in matching.where(
          (row) => row.id != canonicalId,
        )) {
          await (update(pendingSyncOpsTable)..where(
                (row) =>
                    row.entityType.equals('genre') &
                    row.entityId.equals(duplicate.id),
              ))
              .write(
                PendingSyncOpsTableCompanion(entityId: Value(canonicalId)),
              );
          await (delete(
            genresTable,
          )..where((row) => row.id.equals(duplicate.id))).go();
        }
      }
    });
  }

  // --- Conversores a Domain Models ---

  Shelf shelfFromRow(ShelvesTableData r) => Shelf(
    id: r.id,
    name: r.name,
    slug: ShelfSlug.fromCode(r.slug),
    iconKey: r.iconKey,
    colorHex: r.colorHex,
    shelfBoardColorHex: r.shelfBoardColorHex,
    sortOrder: r.sortOrder,
    isVisibleWhenEmpty: r.isVisibleWhenEmpty,
    isHidden: r.isHidden,
    isSystem: r.isSystem,
    preferredSortCode: r.preferredSortCode,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  Book bookFromRow(BooksTableData r) => Book(
    id: r.id,
    title: r.title,
    subtitle: r.subtitle,
    authors: (jsonDecode(r.authorsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(),
    isbn10: r.isbn10,
    isbn13: r.isbn13,
    publisher: r.publisher,
    publishedDate: r.publishedDate,
    pageCount: r.pageCount,
    chaptersTotal: r.chaptersTotal,
    languageCode: r.languageCode,
    description: r.description,
    review: r.review,
    coverUrl: r.coverUrl,
    localCoverPath: r.localCoverPath,
    localSpinePath: r.localSpinePath,
    spineColorHex: r.spineColorHex,
    format: BookFormat.fromCode(r.formatCode),
    seriesId: r.seriesId,
    seriesName: r.seriesName,
    seriesIndex: r.seriesIndex,
    rating: r.rating,
    averageExternalRating: r.averageExternalRating,
    isFavorite: r.isFavorite,
    isPrivate: r.isPrivate,
    shelfId: r.shelfId,
    manualOrder: r.manualOrder,
    stackGroupId: r.stackGroupId,
    currentPage: r.currentPage,
    currentDurationMinutes: r.currentDurationMinutes,
    startedAt: r.startedAt,
    finishedAt: r.finishedAt,
    lastReadAt: r.lastReadAt,
    ebookPath: r.ebookPath,
    pdfPath: r.pdfPath,
    ebookChapterIndex: r.ebookChapterIndex,
    ebookPositionCfi: r.ebookPositionCfi,
    ebookReaderPrefsJson: r.ebookReaderPrefsJson,
    genres: (jsonDecode(r.genresJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(),
    tags: (jsonDecode(r.tagsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  ReadingSession sessionFromRow(ReadingSessionsTableData r) => ReadingSession(
    id: r.id,
    bookId: r.bookId,
    bookReadId: r.bookReadId,
    startedAt: r.startedAt,
    endedAt: r.endedAt,
    durationMinutes: r.durationMinutes,
    pagesRead: r.pagesRead,
    chaptersRead: r.chaptersRead,
    startPage: r.startPage,
    endPage: r.endPage,
    isListening: r.isListening,
    note: r.note,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  BookRead bookReadFromRow(BookReadsTableData r) => BookRead(
    id: r.id,
    bookId: r.bookId,
    readNumber: r.readNumber,
    status: r.status,
    startedAt: r.startedAt,
    finishedAt: r.finishedAt,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  QuoteNote quoteNoteFromRow(QuoteNotesTableData r) => QuoteNote(
    id: r.id,
    bookId: r.bookId,
    content: r.content,
    pageNumber: r.pageNumber,
    chapterIndex: r.chapterIndex,
    kind: QuoteNoteKind.fromCode(r.kind),
    isFavorite: r.isFavorite,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  EbookBookmark bookmarkFromRow(EbookBookmarksTableData r) => EbookBookmark(
    id: r.id,
    bookId: r.bookId,
    chapterIndex: r.chapterIndex,
    scrollFraction: r.scrollFraction,
    label: r.label,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  PurchaseRecord purchaseFromRow(PurchaseRecordsTableData r) => PurchaseRecord(
    id: r.id,
    bookId: r.bookId,
    kind: PurchaseKind.fromCode(r.kind),
    price: r.price,
    currency: r.currency,
    storeOrPerson: r.storeOrPerson,
    date: r.date,
    notes: r.notes,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  ShelfDecoration decorationFromRow(ShelfDecorationsTableData r) =>
      ShelfDecoration(
        id: r.id,
        shelfId: r.shelfId,
        category: r.category,
        itemKey: r.itemKey,
        positionFraction: r.positionFraction,
        scale: r.scale,
        updatedAt: r.updatedAt,
        deletedAt: r.deletedAt,
      );

  ReadingGoal goalFromRow(ReadingGoalsTableData r) => ReadingGoal(
    id: r.id,
    title: r.title,
    metric: GoalMetric.fromCode(r.metric),
    activityFilter: GoalActivityFilter.fromCode(r.activityFilter),
    periodType: GoalPeriodType.fromCode(r.periodType),
    startDate: r.startDate,
    endDate: r.endDate,
    targetAmount: r.targetAmount,
    ringColorHex: r.ringColorHex,
    isPinnedToProfile: r.isPinnedToProfile,
    selectedBookIds: (jsonDecode(r.selectedBookIdsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(),
    personalNote: r.personalNote,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );

  BookSeries seriesFromRow(SeriesTableData r) => BookSeries(
    id: r.id,
    name: r.name,
    description: r.description,
    updatedAt: r.updatedAt,
    deletedAt: r.deletedAt,
  );
}
