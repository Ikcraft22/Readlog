import 'dart:io';
import 'dart:typed_data';

import 'package:epub_pro/epub_pro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/services/ebook_service.dart';

void main() {
  late Directory tempDir;
  late EbookService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('readlog-ebooks-');
    service = EbookService(ebooksDirectory: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('saveEpub and loadEpub roundtrip the bytes', () async {
    final bytes = Uint8List.fromList([80, 75, 3, 4, 1, 2, 3]);
    final path = await service.saveEpub('book-1', bytes);

    expect(path, endsWith('book-1.epub'));
    expect(await service.loadEpub(path), bytes);
  });

  test('saveEpub overwrites the same book file', () async {
    await service.saveEpub('book-1', Uint8List.fromList([1]));
    await service.saveEpub('book-1', Uint8List.fromList([2, 3]));

    final path = '${tempDir.path}${Platform.pathSeparator}book-1.epub';
    expect(await service.loadEpub(path), [2, 3]);
  });

  test('deleteEpub removes the file', () async {
    final path = await service.saveEpub('book-1', Uint8List.fromList([1]));
    await service.deleteEpub(path);
    expect(File(path).existsSync(), isFalse);
  });

  test('parseEpub delegates to the injected parser', () async {
    final expected = EpubBook(title: 'Libro de prueba', chapters: const []);
    final serviceWithParser = EbookService(
      ebooksDirectory: tempDir,
      parser: (bytes) async => expected,
    );

    final parsed = await serviceWithParser.parseEpub(Uint8List.fromList([1]));
    expect(parsed.title, 'Libro de prueba');
  });

  test('flattenChapters walks subchapters depth-first', () {
    final book = EpubBook(
      title: 'Libro',
      chapters: [
        EpubChapter(
          title: 'Cap 1',
          subChapters: [
            EpubChapter(title: 'Cap 1.1'),
            EpubChapter(title: 'Cap 1.2'),
          ],
        ),
        EpubChapter(title: 'Cap 2'),
      ],
    );

    final flat = EbookService.flattenChapters(book);
    expect(flat.map((c) => c.title), ['Cap 1', 'Cap 1.1', 'Cap 1.2', 'Cap 2']);
    expect(EbookService.chapterCount(book), 4);
  });
}
