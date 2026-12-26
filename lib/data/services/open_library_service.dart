import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/book_source.dart';
import 'archive_org_service.dart';
import 'book_search_service.dart' show CatalogRateLimitException;
import 'source_book_result.dart';

/// Búsqueda en Open Library (`openlibrary.org/search.json`).
///
/// Solo se ofrecen obras con `ebook_access == public` y al menos un
/// identificador de archive.org (`ia`), porque el EPUB se descarga desde
/// archive.org; los préstamos (`borrowable`) no tienen descarga libre.
class OpenLibraryService {
  OpenLibraryService({
    http.Client? client,
    ArchiveOrgService? archiveOrg,
  }) : _client = client ?? http.Client(),
       _archiveOrg = archiveOrg ?? ArchiveOrgService(client: client);

  final http.Client _client;
  final ArchiveOrgService _archiveOrg;

  static const _base = 'openlibrary.org';
  static const _resultsPerPage = 25;

  Future<List<SourceBookResult>> searchBooks(String query) async {
    final uri = Uri.https(_base, '/search.json', {
      'q': query.trim(),
      'limit': '$_resultsPerPage',
      'fields':
          'key,title,author_name,cover_i,ia,ebook_access,first_publish_year,language',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 429) {
      throw const CatalogRateLimitException('Open Library');
    }
    if (response.statusCode != 200) {
      throw FormatException('Open Library respondió ${response.statusCode}');
    }
    return _parse(response.body);
  }

  List<SourceBookResult> _parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return const [];
    final docs = decoded['docs'];
    if (docs is! List) return const [];

    final results = <SourceBookResult>[];
    for (final doc in docs) {
      if (doc is! Map<String, dynamic>) continue;
      final result = _parseDoc(doc);
      if (result != null) results.add(result);
    }
    return results;
  }

  SourceBookResult? _parseDoc(Map<String, dynamic> doc) {
    if (doc['ebook_access'] != 'public') return null;
    final iaIds = _stringList(doc['ia']);
    if (iaIds.isEmpty) return null;

    final title = (doc['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) return null;

    final key = doc['key'] as String? ?? '';
    final archiveId = iaIds.first;
    final coverI = doc['cover_i'];
    final coverUrl = coverI is num
        ? 'https://covers.openlibrary.org/b/id/$coverI-M.jpg'
        : null;
    final language = _stringList(doc['language']).firstOrNull;

    return SourceBookResult(
      id: 'ol:$key',
      title: title,
      authors: _stringList(doc['author_name']),
      sourceId: BookSource.openLibrary.id,
      coverUrl: coverUrl,
      detailUrl: 'https://$_base$key',
      language: language,
      downloadEpub: () => _archiveOrg.downloadEpub(archiveId),
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is String) return value.trim().isEmpty ? const [] : [value];
    if (value is List) {
      return [
        for (final item in value)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ];
    }
    return const [];
  }
}
