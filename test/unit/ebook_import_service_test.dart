import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:epub_pro/epub_pro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/ebook_import_service.dart';
import 'package:readlog/data/services/ebook_service.dart';
import 'package:readlog/data/services/gutenberg_service.dart';
import 'package:readlog/data/services/pdf_service.dart';
import 'package:readlog/domain/models/book.dart';

const _epubBytes = [80, 75, 3, 4, 9, 9];

GutenbergBookResult _result() => const GutenbergBookResult(
  id: 1342,
  title: 'Orgullo y prejuicio',
  authors: ['Jane Austen'],
  epubUrl: 'https://www.gutenberg.org/cache/epub/1342/book.epub3.images',
  language: 'en',
);

EpubBook _parsedBook() => EpubBook(
  title: 'Orgullo y prejuicio',
  authors: const ['Jane Austen', 'Austen, Jane'],
  chapters: const [
    EpubChapter(title: 'Cap 1'),
    EpubChapter(
      title: 'Cap 2',
      subChapters: [EpubChapter(title: 'Cap 2.1')],
    ),
    EpubChapter(title: 'Cap 3'),
  ],
);

void main() {
  late Directory tempDir;
  late AppDatabase database;
  late ReadlogRepository repository;
  late EbookImportService importer;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('readlog-import-');
    database = AppDatabase(NativeDatabase.memory());
    repository = ReadlogRepository(database: database);
    await repository.reloadAll();

    final gutenberg = GutenbergService(
      client: MockClient((request) async {
        return http.Response.bytes(_epubBytes, 200);
      }),
    );
    final ebooks = EbookService(
      ebooksDirectory: tempDir,
      parser: (bytes) async => _parsedBook(),
    );
    importer = EbookImportService(
      gutenberg: gutenberg,
      ebooks: ebooks,
      pdfs: PdfService(
        documentsDirectory: tempDir,
        pageCounter: (bytes) async => 120,
      ),
      repository: repository,
    );
  });

  tearDown(() async {
    repository.dispose();
    await database.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('importFromGutenberg creates an ebook book in Por leer', () async {
    final book = await importer.importFromGutenberg(_result());

    expect(book.format, BookFormat.ebook);
    expect(book.title, 'Orgullo y prejuicio');
    // EPUB + Gutendex, sin duplicar a la misma persona.
    expect(book.authors, ['Jane Austen']);
    expect(book.languageCode, 'en');
    expect(book.chaptersTotal, 4); // 3 capítulos + 1 subcapítulo
    expect(book.shelfId, repository.shelfBySlug(ShelfSlug.toRead)!.id);
    expect(book.ebookChapterIndex, isNull);

    final file = File(book.ebookPath!);
    expect(await file.exists(), isTrue);
    expect(await file.readAsBytes(), _epubBytes);
  });

  test(
    'importFromGutenberg falls back to Gutendex title without parse',
    () async {
      final gutenberg = GutenbergService(
        client: MockClient(
          (request) async => http.Response.bytes(_epubBytes, 200),
        ),
      );
      final broken = EbookService(
        ebooksDirectory: tempDir,
        parser: (bytes) async => throw const FormatException('bad epub'),
      );
      final service = EbookImportService(
        gutenberg: gutenberg,
        ebooks: broken,
        repository: repository,
      );

      final book = await service.importFromGutenberg(_result());
      expect(book.title, 'Orgullo y prejuicio');
      expect(book.authors, ['Jane Austen']);
      expect(book.chaptersTotal, isNull);
      expect(book.ebookPath, isNotNull);
    },
  );

  test('attachEpub turns a physical book into mixed', () async {
    final now = DateTime.now().toUtc();
    final physical = Book(
      id: 'book-physical',
      title: 'Cien años de soledad',
      format: BookFormat.paperback,
      shelfId: repository.shelves.first.id,
      createdAt: now,
      updatedAt: now,
    );
    await repository.upsertBook(physical);

    final updated = await importer.attachEpub(
      physical,
      Uint8List.fromList(_epubBytes),
    );

    expect(updated.format, BookFormat.mixed);
    expect(updated.ebookPath, isNotNull);
    expect(updated.chaptersTotal, 4);
    expect(File(updated.ebookPath!).existsSync(), isTrue);
  });

  test('attachEpub keeps ebook format on ebook books', () async {
    final now = DateTime.now().toUtc();
    final ebook = Book(
      id: 'book-ebook',
      title: 'Otro ebook',
      format: BookFormat.ebook,
      shelfId: repository.shelves.first.id,
      createdAt: now,
      updatedAt: now,
    );
    await repository.upsertBook(ebook);

    final updated = await importer.attachEpub(
      ebook,
      Uint8List.fromList(_epubBytes),
    );
    expect(updated.format, BookFormat.ebook);
  });

  test('importPdf creates an ebook book with page progress', () async {
    final book = await importer.importPdf(
      Uint8List.fromList([1, 2, 3]),
      title: 'Memorias',
      pageCount: 120,
    );

    expect(book.format, BookFormat.ebook);
    expect(book.title, 'Memorias');
    expect(book.pdfPath, isNotNull);
    expect(book.pageCount, 120);
    expect(book.shelfId, repository.shelfBySlug(ShelfSlug.toRead)!.id);
    expect(File(book.pdfPath!).existsSync(), isTrue);
  });

  test('attachPdf turns a physical book into mixed', () async {
    final now = DateTime.now().toUtc();
    final physical = Book(
      id: 'book-pdf-physical',
      title: 'Cien años de soledad',
      format: BookFormat.paperback,
      shelfId: repository.shelves.first.id,
      pageCount: 400,
      createdAt: now,
      updatedAt: now,
    );
    await repository.upsertBook(physical);

    final updated = await importer.attachPdf(
      physical,
      Uint8List.fromList([4, 5, 6]),
      pageCount: 120,
    );

    expect(updated.format, BookFormat.mixed);
    expect(updated.pdfPath, isNotNull);
    // El número de páginas físico se conserva.
    expect(updated.pageCount, 400);
    expect(File(updated.pdfPath!).existsSync(), isTrue);
  });

  test('detachPdf removes the file and clears pdf fields', () async {
    final book = await importer.importPdf(
      Uint8List.fromList([7, 8, 9]),
      title: 'El principito',
      pageCount: 96,
    );
    final path = book.pdfPath!;

    final detached = await importer.detachPdf(book);

    expect(detached.pdfPath, isNull);
    expect(detached.format, BookFormat.ebook);
    expect(File(path).existsSync(), isFalse);
  });

  test('detachPdf on mixed book keeps ebook when epub remains', () async {
    final now = DateTime.now().toUtc();
    final mixed = Book(
      id: 'book-mixed',
      title: 'Mixto',
      format: BookFormat.mixed,
      shelfId: repository.shelves.first.id,
      ebookPath: '/tmp/fake.epub',
      pdfPath: '/tmp/fake.pdf',
      createdAt: now,
      updatedAt: now,
    );
    await repository.upsertBook(mixed);

    final detached = await importer.detachPdf(mixed);

    expect(detached.format, BookFormat.ebook);
    expect(detached.pdfPath, isNull);
  });

  test('detachEpub removes the file and clears ebook fields', () async {
    final book = await importer.importFromGutenberg(_result());
    final path = book.ebookPath!;

    final detached = await importer.detachEpub(book);

    expect(detached.ebookPath, isNull);
    expect(detached.ebookChapterIndex, isNull);
    expect(File(path).existsSync(), isFalse);
  });
}
