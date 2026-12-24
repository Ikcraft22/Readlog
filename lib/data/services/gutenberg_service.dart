import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'book_search_service.dart' show CatalogRateLimitException;

/// Resultado de búsqueda en Project Gutenberg vía Gutendex.
class GutenbergBookResult {
  const GutenbergBookResult({
    required this.id,
    required this.title,
    required this.authors,
    this.coverUrl,
    required this.epubUrl,
    this.language,
    this.subjects = const [],
    this.downloadCount,
  });

  /// Id numérico de Gutendex/Gutenberg.
  final int id;
  final String title;
  final List<String> authors;
  final String? coverUrl;

  /// URL directa del EPUB (`formats['application/epub+zip']`).
  final String epubUrl;
  final String? language;
  final List<String> subjects;
  final int? downloadCount;
}

/// Cliente de la API pública Gutendex (Project Gutenberg).
///
/// Gutendex es un servicio de terceros sin límites documentados: las
/// búsquedas van con pausa entre peticiones y los errores HTTP se
/// propagan como [CatalogRateLimitException] cuando toca reintentar.
class GutenbergService {
  GutenbergService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _base = 'gutendex.com';

  /// Busca libros por título o autor. Devuelve solo obras con EPUB
  /// disponible, las más descargadas primero (orden de Gutendex).
  Future<List<GutenbergBookResult>> searchBooks(
    String query, {
    int page = 1,
  }) async {
    final uri = Uri.https(_base, '/books', {
      'search': query.trim(),
      'page': '$page',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 429) {
      throw const CatalogRateLimitException('Project Gutenberg');
    }
    if (response.statusCode != 200) {
      throw FormatException('Gutendex respondió ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (body['results'] as List<dynamic>? ?? const [])
        .map((item) => _parseBook(item as Map<String, dynamic>))
        .whereType<GutenbergBookResult>()
        .toList();
    return results;
  }

  /// Descarga el EPUB de un resultado como bytes.
  Future<Uint8List> downloadEpub(GutenbergBookResult book) async {
    // Los EPUB pueden ser de varios MB: margen amplio pero acotado.
    final response = await _client
        .get(Uri.parse(book.epubUrl))
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 429) {
      throw const CatalogRateLimitException('Project Gutenberg');
    }
    if (response.statusCode != 200) {
      throw FormatException(
        'No se pudo descargar el EPUB (${response.statusCode})',
      );
    }
    return response.bodyBytes;
  }

  /// Descarga el EPUB por id de Gutendex (buscando sus formatos).
  Future<Uint8List> downloadEpubById(int id) async {
    final response = await _client
        .get(Uri.https(_base, '/books/$id'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw FormatException('Gutendex respondió ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final formats = body['formats'] as Map<String, dynamic>? ?? const {};
    final epubUrl = formats['application/epub+zip'] as String?;
    if (epubUrl == null) {
      throw const FormatException('Este libro no tiene EPUB disponible');
    }
    final epub = await _client
        .get(Uri.parse(epubUrl))
        .timeout(const Duration(seconds: 60));
    if (epub.statusCode != 200) {
      throw FormatException(
        'No se pudo descargar el EPUB (${epub.statusCode})',
      );
    }
    return epub.bodyBytes;
  }

  GutenbergBookResult? _parseBook(Map<String, dynamic> item) {
    final formats = item['formats'] as Map<String, dynamic>? ?? const {};
    final epubUrl = formats['application/epub+zip'] as String?;
    if (epubUrl == null || epubUrl.isEmpty) return null;

    final title = (item['title'] as String? ?? '').trim();
    if (title.isEmpty) return null;

    final authors = (item['authors'] as List<dynamic>? ?? const [])
        .map((a) => (a as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final subjects = (item['subjects'] as List<dynamic>? ?? const [])
        .map((s) => s.toString())
        .toList();

    final covers = formats['image/jpeg'] as String?;

    return GutenbergBookResult(
      id: (item['id'] as num).toInt(),
      title: title,
      authors: authors,
      coverUrl: covers,
      epubUrl: epubUrl,
      language:
          item['languages'] is List && (item['languages'] as List).isNotEmpty
          ? (item['languages'] as List).first.toString()
          : null,
      subjects: subjects,
      downloadCount: (item['download_count'] as num?)?.toInt(),
    );
  }
}
