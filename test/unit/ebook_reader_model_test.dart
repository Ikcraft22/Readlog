import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/ebook_reader_prefs.dart';

Book _book({
  String? ebookPath,
  int? chapterIndex,
  String? positionCfi,
  int? chaptersTotal,
  int? pageCount,
  int currentPage = 0,
}) {
  final now = DateTime.utc(2025, 1, 1);
  return Book(
    id: 'b1',
    title: 'Libro',
    shelfId: 's1',
    format: BookFormat.ebook,
    ebookPath: ebookPath,
    ebookChapterIndex: chapterIndex,
    ebookPositionCfi: positionCfi,
    chaptersTotal: chaptersTotal,
    pageCount: pageCount,
    currentPage: currentPage,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('Book.progressFraction con ebook', () {
    test('capítulo + scroll sobre total de capítulos', () {
      final book = _book(
        ebookPath: '/tmp/b.epub',
        chapterIndex: 2,
        positionCfi: jsonEncode({'scroll': 0.5}),
        chaptersTotal: 10,
      );
      // (2 + 0.5) / 10 = 0.25
      expect(book.progressFraction, closeTo(0.25, 0.001));
      expect(book.progressPercent, 25);
    });

    test('sin capítulo empezado usa progreso de páginas', () {
      final book = _book(
        ebookPath: '/tmp/b.epub',
        chaptersTotal: 10,
        pageCount: 100,
        currentPage: 40,
      );
      expect(book.progressFraction, closeTo(0.4, 0.001));
    });

    test('posición corrupta cuenta como scroll 0', () {
      final book = _book(
        ebookPath: '/tmp/b.epub',
        chapterIndex: 1,
        positionCfi: 'no-es-json',
        chaptersTotal: 4,
      );
      expect(book.ebookScrollFraction, 0);
      expect(book.progressFraction, closeTo(0.25, 0.001));
    });

    test('último capítulo completo llega a 1.0', () {
      final book = _book(
        ebookPath: '/tmp/b.epub',
        chapterIndex: 9,
        positionCfi: jsonEncode({'scroll': 1.0}),
        chaptersTotal: 10,
      );
      expect(book.progressFraction, 1.0);
    });
  });

  group('EbookReaderPrefs', () {
    test('roundtrip JSON', () {
      const prefs = EbookReaderPrefs(
        fontScale: 1.4,
        lineHeight: 1.8,
        theme: 'dark',
      );
      final parsed = EbookReaderPrefs.fromJsonString(prefs.toJsonString());
      expect(parsed?.fontScale, 1.4);
      expect(parsed?.lineHeight, 1.8);
      expect(parsed?.theme, 'dark');
    });

    test('null o inválido devuelven null', () {
      expect(EbookReaderPrefs.fromJsonString(null), isNull);
      expect(EbookReaderPrefs.fromJsonString(''), isNull);
      expect(EbookReaderPrefs.fromJsonString('[1,2]'), isNull);
      expect(EbookReaderPrefs.fromJsonString('{bad'), isNull);
    });

    test('valores ausentes usan los mismos defaults que AppSettings', () {
      final parsed = EbookReaderPrefs.fromJsonString('{}');
      expect(parsed?.fontScale, 1.0);
      expect(parsed?.lineHeight, 1.5);
      expect(parsed?.theme, 'sepia');
    });
  });
}
