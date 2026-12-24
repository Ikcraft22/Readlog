import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readlog/data/services/book_search_service.dart';
import 'package:readlog/data/services/gutenberg_service.dart';

Map<String, dynamic> _gutendexBook({
  required int id,
  required String title,
  String? epubUrl =
      'https://www.gutenberg.org/cache/epub/1342/pg1342.epub3.images',
  String? cover =
      'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg',
}) => {
  'id': id,
  'title': title,
  'authors': [
    {'name': 'Autora Ejemplo', 'birth_year': 1900, 'death_year': 1980},
  ],
  'languages': ['es'],
  'subjects': ['Ficción', 'Clásicos'],
  'download_count': 12345,
  'formats': {
    if (epubUrl != null) 'application/epub+zip': epubUrl,
    if (cover != null) 'image/jpeg': cover,
    'text/html': 'https://www.gutenberg.org/files/1342/1342-h/1342-h.htm',
  },
};

void main() {
  test('searchBooks parses results and skips books without EPUB', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'gutendex.com');
      expect(request.url.path, '/books');
      return http.Response(
        jsonEncode({
          'count': 2,
          'results': [
            _gutendexBook(id: 1342, title: 'Orgullo y prejuicio'),
            _gutendexBook(id: 9999, title: 'Sin EPUB', epubUrl: null),
          ],
        }),
        200,
      );
    });
    final service = GutenbergService(client: client);

    final results = await service.searchBooks('orgullo');

    expect(results, hasLength(1));
    final book = results.single;
    expect(book.id, 1342);
    expect(book.title, 'Orgullo y prejuicio');
    expect(book.authors, ['Autora Ejemplo']);
    expect(book.coverUrl, contains('pg1342.cover'));
    expect(book.epubUrl, contains('pg1342.epub3'));
    expect(book.language, 'es');
    expect(book.downloadCount, 12345);
  });

  test('searchBooks throws CatalogRateLimitException on 429', () async {
    final client = MockClient(
      (request) async => http.Response('slow down', 429),
    );
    final service = GutenbergService(client: client);

    expect(
      () => service.searchBooks('cervantes'),
      throwsA(isA<CatalogRateLimitException>()),
    );
  });

  test('downloadEpub returns the file bytes', () async {
    final client = MockClient((request) async {
      if (request.url.host == 'gutendex.com') {
        return http.Response(
          jsonEncode(_gutendexBook(id: 1342, title: 'Orgullo')),
          200,
        );
      }
      return http.Response.bytes([1, 2, 3, 4], 200);
    });
    final service = GutenbergService(client: client);

    final bytes = await service.downloadEpubById(1342);
    expect(bytes, [1, 2, 3, 4]);
  });

  test('downloadEpubById rejects books without EPUB format', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode(_gutendexBook(id: 5, title: 'X', epubUrl: null)),
        200,
      ),
    );
    final service = GutenbergService(client: client);

    expect(() => service.downloadEpubById(5), throwsFormatException);
  });
}
