import 'package:http/http.dart' as http;

import '../../domain/models/book_source.dart';
import 'gutenberg_service.dart';
import 'google_site_search_service.dart';
import 'internet_archive_service.dart';
import 'open_library_service.dart';
import 'source_book_result.dart';

/// Despacha las búsquedas según la [BookSource] elegida:
///
/// - `api`: adaptador propio que devuelve resultados importables.
/// - `site`: Google Custom Search si hay credenciales; si no, devuelve
///   null y la interfaz abre `GoogleSiteSearchService.searchUrl` en el
///   navegador.
class BookSourceSearchService {
  BookSourceSearchService({
    GutenbergService? gutenberg,
    OpenLibraryService? openLibrary,
    InternetArchiveService? internetArchive,
    GoogleSiteSearchService? googleSite,
    http.Client? client,
  }) : _gutenberg = gutenberg ?? GutenbergService(client: client),
       _openLibrary = openLibrary ?? OpenLibraryService(client: client),
       _internetArchive =
           internetArchive ?? InternetArchiveService(client: client),
       _googleSite = googleSite ?? GoogleSiteSearchService(client: client);

  final GutenbergService _gutenberg;
  final OpenLibraryService _openLibrary;
  final InternetArchiveService _internetArchive;
  final GoogleSiteSearchService _googleSite;

  /// Busca en la fuente. Devuelve null cuando la fuente es `site` y no
  /// hay credenciales de Google Custom Search (toca abrir el navegador).
  Future<List<SourceBookResult>?> search(
    BookSource source,
    String query, {
    String googleApiKey = '',
    String googleCx = '',
  }) async {
    switch (source.kind) {
      case BookSourceKind.api:
        final results = await _searchApi(source.id, query);
        return [for (final r in results) _withSource(r, source.id)];
      case BookSourceKind.site:
        if (!GoogleSiteSearchService.hasCredentials(googleApiKey, googleCx)) {
          return null;
        }
        final results = await _googleSite.search(
          source.domain,
          query,
          apiKey: googleApiKey,
          cx: googleCx,
        );
        return [for (final r in results) _withSource(r, source.id)];
    }
  }

  Future<List<SourceBookResult>> _searchApi(String sourceId, String query) {
    return switch (sourceId) {
      'gutenberg' => _searchGutenberg(query),
      'openlibrary' => _openLibrary.searchBooks(query),
      'archive' => _internetArchive.searchBooks(query),
      _ => Future.value(const <SourceBookResult>[]),
    };
  }

  Future<List<SourceBookResult>> _searchGutenberg(String query) async {
    final results = await _gutenberg.searchBooks(query);
    return [
      for (final result in results)
        SourceBookResult(
          id: 'pg:${result.id}',
          title: result.title,
          authors: result.authors,
          sourceId: BookSource.gutenberg.id,
          coverUrl: result.coverUrl,
          detailUrl: 'https://www.gutenberg.org/ebooks/${result.id}',
          language: result.language,
          downloadEpub: () => _gutenberg.downloadEpub(result),
        ),
    ];
  }

  static SourceBookResult _withSource(SourceBookResult result, String id) =>
      SourceBookResult(
        id: result.id,
        title: result.title,
        authors: result.authors,
        sourceId: id,
        coverUrl: result.coverUrl,
        detailUrl: result.detailUrl,
        language: result.language,
        downloadEpub: result.downloadEpub,
      );
}
