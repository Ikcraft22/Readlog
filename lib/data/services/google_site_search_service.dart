import 'dart:convert';

import 'package:http/http.dart' as http;

import 'book_search_service.dart' show CatalogRateLimitException;
import 'source_book_result.dart';

/// Búsqueda web `site:<dominio> <título>` para las fuentes sin API.
///
/// Con credenciales de Google Custom Search (API key + CX) devuelve los
/// resultados dentro de la app; sin ellas, [searchUrl] construye la URL
/// de Google para abrirla en el navegador.
class GoogleSiteSearchService {
  GoogleSiteSearchService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const _apiBase = 'www.googleapis.com';
  static const _resultsPerPage = 10;

  /// URL de Google con la consulta `site:<domain> <query>`.
  static String searchUrl(String domain, String query) {
    final q = 'site:$domain ${query.trim()}';
    return Uri.https('www.google.com', '/search', {'q': q}).toString();
  }

  /// true si hay credenciales configuradas para buscar dentro de la app.
  static bool hasCredentials(String apiKey, String cx) =>
      apiKey.trim().isNotEmpty && cx.trim().isNotEmpty;

  /// Busca en el dominio con Google Custom Search. Los resultados son
  /// enlaces a páginas del sitio (`downloadEpub == null`): no se pueden
  /// importar, solo abrir.
  Future<List<SourceBookResult>> search(
    String domain,
    String query, {
    required String apiKey,
    required String cx,
  }) async {
    final uri = Uri.https(_apiBase, '/customsearch/v1', {
      'key': apiKey.trim(),
      'cx': cx.trim(),
      'q': 'site:$domain ${query.trim()}',
      'num': '$_resultsPerPage',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode == 429 || response.statusCode == 403) {
      throw const CatalogRateLimitException('Google');
    }
    if (response.statusCode != 200) {
      throw FormatException('Google respondió ${response.statusCode}');
    }
    return _parse(response.body);
  }

  List<SourceBookResult> _parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return const [];
    final items = decoded['items'];
    if (items is! List) return const [];

    final results = <SourceBookResult>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      final link = item['link'] as String? ?? '';
      final title = (item['title'] as String?)?.trim() ?? '';
      if (link.isEmpty || title.isEmpty) continue;
      results.add(
        SourceBookResult(
          id: link,
          title: title,
          authors: const [],
          sourceId: '',
          coverUrl: _thumbnail(item),
          detailUrl: link,
        ),
      );
    }
    return results;
  }

  /// CSE devuelve la miniatura de la página en `pagemap.cse_thumbnail`.
  static String? _thumbnail(Map<String, dynamic> item) {
    final pageMap = item['pagemap'];
    if (pageMap is! Map<String, dynamic>) return null;
    final thumbs = pageMap['cse_thumbnail'];
    if (thumbs is! List || thumbs.isEmpty) return null;
    final first = thumbs.first;
    if (first is! Map<String, dynamic>) return null;
    return first['src'] as String?;
  }
}
