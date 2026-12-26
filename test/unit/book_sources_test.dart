import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readlog/data/services/archive_org_service.dart';
import 'package:readlog/data/services/google_site_search_service.dart';
import 'package:readlog/data/services/internet_archive_service.dart';
import 'package:readlog/data/services/open_library_service.dart';
import 'package:readlog/domain/models/book_source.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';

void main() {
  group('BookSource', () {
    test('defaults include the three API sources', () {
      final sources = BookSource.defaultList;
      expect(sources.map((s) => s.id), ['gutenberg', 'openlibrary', 'archive']);
      expect(sources.every((s) => s.kind == BookSourceKind.api), isTrue);
    });

    test('json roundtrip preserves fields', () {
      const source = BookSource(
        id: 'custom-1',
        name: 'ManyBooks',
        domain: 'manybooks.net',
        kind: BookSourceKind.site,
        enabled: false,
        isCustom: true,
      );
      final restored = BookSource.fromJson(source.toJson());
      expect(restored.id, 'custom-1');
      expect(restored.name, 'ManyBooks');
      expect(restored.domain, 'manybooks.net');
      expect(restored.kind, BookSourceKind.site);
      expect(restored.enabled, isFalse);
      expect(restored.isCustom, isTrue);
    });
  });

  group('AppSettings book sources', () {
    test('defaults to the predefined sources', () {
      const settings = AppSettings();
      expect(settings.bookSources.map((s) => s.id), [
        'gutenberg',
        'openlibrary',
        'archive',
      ]);
      expect(settings.googleCseApiKey, isEmpty);
      expect(settings.googleCseCx, isEmpty);
    });

    test('fromJson keeps a custom source list', () {
      final settings = AppSettings.fromJson({
        'bookSources': [
          BookSource.gutenberg.toJson(),
          const BookSource(
            id: 'x',
            name: 'Foo',
            domain: 'foo.com',
            kind: BookSourceKind.site,
            isCustom: true,
          ).toJson(),
        ],
        'googleCseApiKey': 'key',
        'googleCseCx': 'cx',
      });
      expect(settings.bookSources, hasLength(2));
      expect(settings.bookSources.last.isCustom, isTrue);
      expect(settings.googleCseApiKey, 'key');
      expect(settings.googleCseCx, 'cx');
    });

    test('fromJson without the field falls back to defaults', () {
      final settings = AppSettings.fromJson(const {});
      expect(settings.bookSources, hasLength(3));
    });
  });

  group('OpenLibraryService', () {
    test('searchBooks returns only public ebooks with archive id', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'openlibrary.org');
        return http.Response(
          jsonEncode({
            'docs': [
              {
                'key': '/works/OL1W',
                'title': 'Moby Dick',
                'author_name': ['Herman Melville'],
                'cover_i': 123,
                'ia': ['moby_id'],
                'ebook_access': 'public',
                'language': ['eng'],
              },
              {
                'key': '/works/OL2W',
                'title': 'Préstamo',
                'ia': ['loan_id'],
                'ebook_access': 'borrowable',
              },
              {
                'key': '/works/OL3W',
                'title': 'Sin archivo',
                'ebook_access': 'public',
              },
            ],
          }),
          200,
        );
      });
      final service = OpenLibraryService(client: client);

      final results = await service.searchBooks('moby');

      expect(results, hasLength(1));
      final result = results.single;
      expect(result.title, 'Moby Dick');
      expect(result.authors, ['Herman Melville']);
      expect(result.coverUrl, contains('covers.openlibrary.org/b/id/123'));
      expect(result.detailUrl, 'https://openlibrary.org/works/OL1W');
      expect(result.language, 'eng');
      expect(result.canDownload, isTrue);
    });

    test('downloadEpub resolves the epub through archive.org metadata', () async {
      final client = MockClient((request) async {
        if (request.url.host == 'openlibrary.org') {
          return http.Response(
            jsonEncode({
              'docs': [
                {
                  'key': '/works/OL1W',
                  'title': 'T',
                  'ia': ['item1'],
                  'ebook_access': 'public',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/metadata/item1') {
          return http.Response(
            jsonEncode({
              'files': [
                {'name': 'item1_text.pdf'},
                {'name': 'item1.epub'},
                {'name': 'item1_djvu.txt'},
              ],
            }),
            200,
          );
        }
        expect(request.url.path, '/download/item1/item1.epub');
        return http.Response.bytes([7, 7], 200);
      });
      final service = OpenLibraryService(client: client);

      final results = await service.searchBooks('x');
      final bytes = await results.single.downloadEpub!();

      expect(bytes, [7, 7]);
    });
  });

  group('InternetArchiveService', () {
    test('searchBooks parses advancedsearch docs', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'archive.org');
        expect(request.url.path, '/advancedsearch.php');
        return http.Response(
          jsonEncode({
            'response': {
              'docs': [
                {
                  'identifier': 'foo00bar',
                  'title': 'Foo',
                  'creator': ['Author A', 'Author B'],
                },
                {'identifier': 'no-title'},
              ],
            },
          }),
          200,
        );
      });
      final service = InternetArchiveService(client: client);

      final results = await service.searchBooks('foo');

      expect(results, hasLength(1));
      final result = results.single;
      expect(result.id, 'ia:foo00bar');
      expect(result.title, 'Foo');
      expect(result.authors, ['Author A', 'Author B']);
      expect(result.detailUrl, 'https://archive.org/details/foo00bar');
      expect(result.canDownload, isTrue);
    });
  });

  group('ArchiveOrgService', () {
    test('epubDownloadUrl prefers {id}.epub', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'files': [
              {'name': 'item_epub.epub'},
              {'name': 'item.epub'},
              {'name': 'item.pdf'},
            ],
          }),
          200,
        );
      });
      final service = ArchiveOrgService(client: client);

      final url = await service.epubDownloadUrl('item');

      expect(url, 'https://archive.org/download/item/item.epub');
    });
  });

  group('GoogleSiteSearchService', () {
    test('searchUrl builds site: query', () {
      final url = GoogleSiteSearchService.searchUrl('manybooks.net', 'dune');
      final uri = Uri.parse(url);
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/search');
      expect(uri.queryParameters['q'], 'site:manybooks.net dune');
    });

    test('hasCredentials requires both key and cx', () {
      expect(GoogleSiteSearchService.hasCredentials('', ''), isFalse);
      expect(GoogleSiteSearchService.hasCredentials('k', ''), isFalse);
      expect(GoogleSiteSearchService.hasCredentials('', 'c'), isFalse);
      expect(GoogleSiteSearchService.hasCredentials('k', 'c'), isTrue);
    });

    test('search parses CSE items', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'www.googleapis.com');
        expect(request.url.path, '/customsearch/v1');
        expect(request.url.queryParameters['q'], 'site:foo.com dune');
        return http.Response(
          jsonEncode({
            'items': [
              {
                'title': 'Dune - Foo',
                'link': 'https://foo.com/dune',
                'pagemap': {
                  'cse_thumbnail': [
                    {'src': 'https://foo.com/thumb.jpg'},
                  ],
                },
              },
              {'link': 'https://foo.com/no-title'},
            ],
          }),
          200,
        );
      });
      final service = GoogleSiteSearchService(client: client);

      final results = await service.search(
        'foo.com',
        'dune',
        apiKey: 'k',
        cx: 'c',
      );

      expect(results, hasLength(1));
      expect(results.single.title, 'Dune - Foo');
      expect(results.single.detailUrl, 'https://foo.com/dune');
      expect(results.single.coverUrl, 'https://foo.com/thumb.jpg');
      expect(results.single.canDownload, isFalse);
    });
  });
}
