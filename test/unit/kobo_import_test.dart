import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

import 'package:readlog/data/services/kobo_import_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/shelf.dart';

void main() {
  final shelves = [
    Shelf(
      id: 'reading',
      name: 'Leyendo',
      slug: ShelfSlug.reading,
      updatedAt: DateTime.utc(2025),
    ),
    Shelf(
      id: 'finished',
      name: 'Terminado',
      slug: ShelfSlug.finished,
      updatedAt: DateTime.utc(2025),
    ),
    Shelf(
      id: 'toread',
      name: 'Por Leer',
      slug: ShelfSlug.toRead,
      updatedAt: DateTime.utc(2025),
    ),
  ];

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kobo_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  String createDb(void Function(sq.Database db) fill) {
    final path = '${dir.path}/KoboReader.sqlite';
    final db = sq.sqlite3.open(path);
    fill(db);
    db.dispose();
    return path;
  }

  test('importa progreso, valoración y citas de una base completa', () {
    final path = createDb((db) {
      db.execute('''
        CREATE TABLE content (
          ContentID TEXT, ContentType INTEGER, Title TEXT, Attribution TEXT,
          Publisher TEXT, ISBN TEXT, ReadStatus INTEGER,
          ___PercentRead INTEGER, Rating REAL
        )''');
      db.execute('''
        CREATE TABLE Bookmark (
          VolumeID TEXT, Text TEXT, Annotation TEXT, DateCreated TEXT
        )''');
      db.execute(
        "INSERT INTO content VALUES "
        "('b1', 6, 'Cien años de soledad', 'García Márquez', 'Sudamericana', "
        "'9780307474728', 2, 100, 4.5), "
        "('b2', 6, 'Libro sin leer', 'Autora', NULL, NULL, 0, 0, 0)",
      );
      db.execute(
        "INSERT INTO Bookmark VALUES ('b1', 'Muchos años después', 'Gran inicio', '2025-01-01')",
      );
    });

    final result = KoboImportService.importFromFile(
      sqlitePath: path,
      existingBooks: const [],
      shelves: shelves,
    );

    expect(result.booksToUpsert, hasLength(2));
    final finished = result.booksToUpsert.firstWhere(
      (b) => b.title == 'Cien años de soledad',
    );
    expect(finished.shelfId, 'finished');
    expect(finished.rating, 4.5);
    expect(finished.isbn13, '9780307474728');
    final unread = result.booksToUpsert.firstWhere(
      (b) => b.title == 'Libro sin leer',
    );
    expect(unread.shelfId, 'toread');
    expect(unread.rating, isNull);
    expect(result.quotesToInsert, hasLength(2));
    expect(result.summary.ratingsImported, 1);
  });

  test('tolera una base sin columnas de valoración ni tabla Bookmark', () {
    final path = createDb((db) {
      db.execute('''
        CREATE TABLE content (
          ContentID TEXT, ContentType INTEGER, Title TEXT, Attribution TEXT
        )''');
      db.execute(
        "INSERT INTO content VALUES ('b1', 6, 'Solo título', 'Autor')",
      );
    });

    final result = KoboImportService.importFromFile(
      sqlitePath: path,
      existingBooks: const [],
      shelves: shelves,
    );

    expect(result.booksToUpsert, hasLength(1));
    expect(result.booksToUpsert.single.shelfId, 'toread');
    expect(result.quotesToInsert, isEmpty);
    expect(result.summary.ratingsImported, 0);
  });

  test('no sobrescribe la valoración propia de un libro existente', () {
    final path = createDb((db) {
      db.execute('''
        CREATE TABLE content (
          ContentID TEXT, ContentType INTEGER, Title TEXT, Attribution TEXT,
          ReadStatus INTEGER, ___PercentRead INTEGER, Rating REAL
        )''');
      db.execute(
        "INSERT INTO content VALUES ('b1', 6, 'Mi libro', 'A', 2, 100, 2)",
      );
    });
    final mine = Book(
      id: 'mine',
      title: 'Mi libro',
      shelfId: 'finished',
      rating: 5,
      pageCount: 100,
      currentPage: 100,
      finishedAt: DateTime.utc(2025),
      createdAt: DateTime.utc(2025),
      updatedAt: DateTime.utc(2025),
    );

    final result = KoboImportService.importFromFile(
      sqlitePath: path,
      existingBooks: [mine],
      shelves: shelves,
    );

    // Sin cambios de progreso ni de valoración: no hay nada que actualizar.
    expect(result.booksToUpsert, isEmpty);
    expect(result.summary.ratingsImported, 0);
  });

  test('rechaza un archivo que no es una base de Kobo', () {
    final path = createDb((db) => db.execute('CREATE TABLE otra (x TEXT)'));
    expect(
      () => KoboImportService.importFromFile(
        sqlitePath: path,
        existingBooks: const [],
        shelves: shelves,
      ),
      throwsFormatException,
    );
  });
}
