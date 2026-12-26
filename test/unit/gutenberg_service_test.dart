import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readlog/data/services/book_search_service.dart';
import 'package:readlog/data/services/gutenberg_service.dart';

String _opdsFeed(List<Map<String, String>> books) => '''
<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
${books.map(_entryXml).join('\n')}
</feed>
''';

String _entryXml(Map<String, String> book) => '''
<entry>
<id>https://www.gutenberg.org/ebooks/${book['id']}.opds</id>
<title>${book['title']}</title>
<content type="text">${book['author'] ?? ''}</content>
<link rel="subsection" href="/ebooks/${book['id']}.opds"/>
</entry>
''';

Map<String, String> _book(int id, String title, [String? author]) => {
  'id': '$id',
  'title': title,
  'author': ?author,
};

void main() {
  test('searchBooks parses OPDS entries', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'www.gutenberg.org');
      expect(request.url.path, '/ebooks/search.opds/');
      expect(request.url.queryParameters['query'], 'orgullo');
      return http.Response(
        _opdsFeed([
          _book(1342, 'Pride and Prejudice', 'Jane Austen'),
          _book(84, 'Frankenstein', 'Mary Shelley'),
        ]),
        200,
      );
    });
    final service = GutenbergService(client: client);

    final results = await service.searchBooks('orgullo');

    expect(results, hasLength(2));
    final book = results.first;
    expect(book.id, 1342);
    expect(book.title, 'Pride and Prejudice');
    expect(book.authors, ['Jane Austen']);
    expect(book.epubUrl, 'https://www.gutenberg.org/ebooks/1342.epub3.images');
    expect(book.coverUrl, contains('/cache/epub/1342/pg1342.cover'));
    expect(results.last.id, 84);
  });

  test('searchBooks skips entries without id or title', () async {
    final client = MockClient(
      (request) async => http.Response(
        '''
<feed xmlns="http://www.w3.org/2005/Atom">
<entry><id>not-a-url</id><title>Sin id</title></entry>
<entry><id>https://www.gutenberg.org/ebooks/5.opds</id><title>  </title></entry>
<entry><id>https://www.gutenberg.org/ebooks/7.opds</id><title>Valido</title></entry>
</feed>
''',
        200,
      ),
    );
    final service = GutenbergService(client: client);

    final results = await service.searchBooks('x');
    expect(results.map((b) => b.id), [7]);
  });

  test('searchBooks sends start_index for page > 1', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['start_index'], '26');
      return http.Response(_opdsFeed(const []), 200);
    });
    final service = GutenbergService(client: client);

    await service.searchBooks('austen', page: 2);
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
    final client = MockClient(
      (request) async => http.Response.bytes([1, 2, 3, 4], 200),
    );
    final service = GutenbergService(client: client);

    final book = GutenbergBookResult(
      id: 1342,
      title: 'Orgullo',
      authors: const [],
      epubUrl: GutenbergService.epubUrlForId(1342),
    );
    final bytes = await service.downloadEpub(book);
    expect(bytes, [1, 2, 3, 4]);
  });

  test('downloadEpub falls back to EPUB2 when EPUB3 is missing', () async {
    final requested = <String>[];
    final client = MockClient((request) async {
      requested.add(request.url.toString());
      if (request.url.path.contains('epub3')) {
        return http.Response('not found', 404);
      }
      return http.Response.bytes([9, 9], 200);
    });
    final service = GutenbergService(client: client);

    final bytes = await service.downloadEpubById(5);

    expect(bytes, [9, 9]);
    expect(requested, hasLength(2));
    expect(requested.last, contains('ebooks/5.epub.images'));
  });
}
