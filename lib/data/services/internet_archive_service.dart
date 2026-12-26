import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/book_source.dart';
import 'archive_org_service.dart';
import 'book_search_service.dart' show CatalogRateLimitException;
import 'source_book_result.dart';

/// Búsqueda en Internet Archive (`archive.org/advancedsearch.php`).
///
/// Devuelve textos (`mediatype:texts`) con título o creador que case con
/// la consulta. El EPUB se resuelve al importar, consultando los metadatos
/// del identificador.
class InternetArchiveService {
  InternetArchiveService({
    http.Client? client,
    ArchiveOrgService? archiveOrg,
  }) : _client = client ?? http.Client(),
       _archiveOrg = archiveOrg ?? ArchiveOrgService(client: client);

  final http.Client _client;
  final ArchiveOrgService _archiveOrg;

  static const _base = 'archive.org';
  static const _resultsPerPage = 25;

  Future<List<SourceBookResult>> searchBooks(String query) async {
    final q = 'mediatype:texts AND (title:(${_escape(query)}) '
        'OR creator:(${_escape(query)}))';
    final uri = Uri.https(_base, '/advancedsearch.php', {
      'q': q,
      'fl[]': ['identifier', 'title', 'creator', 'year'],
      'rows': '$_resultsPerPage',
      'page': '1',
      'output': 'json',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 429) {
      throw const CatalogRateLimitException('Internet Archive');
    }
    if (response.statusCode != 200) {
      throw FormatException(
        'Internet Archive respondió ${response.statusCode}',
      );
    }
    return _parse(response.body);
  }

  /// Los valores de la consulta van entre comillas para que un título con
  /// espacios o signos no rompa la sintaxis de archive.org.
  static String _escape(String query) =>
      query.trim().replaceAll('"', ' ').replaceAll(RegExp(r'\s+'), ' ');

  List<SourceBookResult> _parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return const [];
    final response = decoded['response'];
    if (response is! Map<String, dynamic>) return const [];
    final docs = response['docs'];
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
    final identifier = doc['identifier'] as String? ?? '';
    if (identifier.isEmpty) return null;

    final title = _firstString(doc['title']);
    if (title == null || title.isEmpty) return null;

    return SourceBookResult(
      id: 'ia:$identifier',
      title: title,
      authors: _stringList(doc['creator']),
      sourceId: BookSource.internetArchive.id,
      coverUrl: 'https://$_base/services/img/$identifier',
      detailUrl: 'https://$_base/details/$identifier',
      downloadEpub: () => _archiveOrg.downloadEpub(identifier),
    );
  }

  static String? _firstString(Object? value) {
    if (value is String) return value;
    if (value is List && value.isNotEmpty && value.first is String) {
      return value.first as String;
    }
    return null;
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
