import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'book_search_service.dart' show CatalogRateLimitException;

/// Resultado de búsqueda en Project Gutenberg.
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

  /// Id numérico de Project Gutenberg.
  final int id;
  final String title;
  final List<String> authors;
  final String? coverUrl;

  /// URL de descarga del EPUB (`/ebooks/{id}.epub3.images`).
  final String epubUrl;
  final String? language;
  final List<String> subjects;
  final int? downloadCount;
}

/// Cliente de Project Gutenberg usando el feed OPDS oficial
/// (`gutenberg.org/ebooks/search.opds/`).
///
/// Gutendex (la API comunitaria usada antes) es un servicio de un solo
/// mantenedor que se cae con frecuencia; el catálogo OPDS de Gutenberg es
/// el canal oficial y estable. Los EPUB se descargan directamente de
/// `gutenberg.org`, que redirige al archivo real en su caché.
class GutenbergService {
  GutenbergService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _base = 'www.gutenberg.org';
  static const _booksPerPage = 25;

  /// Busca libros por título, autor o palabra clave. Devuelve las obras
  /// de la página pedida (25 por página, orden del catálogo de Gutenberg).
  Future<List<GutenbergBookResult>> searchBooks(
    String query, {
    int page = 1,
  }) async {
    final uri = Uri.https(_base, '/ebooks/search.opds/', {
      'query': query.trim(),
      if (page > 1) 'start_index': '${(page - 1) * _booksPerPage + 1}',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 429) {
      throw const CatalogRateLimitException('Project Gutenberg');
    }
    if (response.statusCode != 200) {
      throw FormatException('Gutenberg respondió ${response.statusCode}');
    }
    return _parseFeed(response.body);
  }

  /// Descarga el EPUB de un resultado como bytes.
  ///
  /// Prueba primero el EPUB3 y, si el libro solo tiene EPUB2, reintenta
  /// con la variante sin `3`.
  Future<Uint8List> downloadEpub(GutenbergBookResult book) async {
    var response = await _getEpub(book.epubUrl);
    if (response == null || response.statusCode == 404) {
      final fallback = book.epubUrl.replaceFirst('epub3.images', 'epub.images');
      if (fallback != book.epubUrl) {
        response = await _getEpub(fallback);
      }
    }
    if (response == null) {
      throw const FormatException('No se pudo descargar el EPUB');
    }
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

  Future<http.Response?> _getEpub(String url) async {
    // Los EPUB pueden ser de varios MB: margen amplio pero acotado.
    try {
      return await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 60));
    } on Object {
      return null;
    }
  }

  /// Descarga el EPUB por id de Project Gutenberg.
  Future<Uint8List> downloadEpubById(int id) {
    return downloadEpub(_resultForId(id));
  }

  /// Construye la URL del EPUB a partir del id de Gutenberg.
  static String epubUrlForId(int id) =>
      'https://$_base/ebooks/$id.epub3.images';

  static GutenbergBookResult _resultForId(int id) => GutenbergBookResult(
    id: id,
    title: '',
    authors: const [],
    epubUrl: epubUrlForId(id),
  );

  /// Portada de tamaño medio del catálogo de Gutenberg.
  static String? coverUrlForId(int id) =>
      'https://$_base/cache/epub/$id/pg$id.cover.medium.jpg';

  List<GutenbergBookResult> _parseFeed(String body) {
    final document = XmlDocument.parse(body);
    final results = <GutenbergBookResult>[];
    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.name.local != 'entry') continue;
      final book = _parseEntry(element);
      if (book != null) results.add(book);
    }
    return results;
  }

  GutenbergBookResult? _parseEntry(XmlElement entry) {
    final id = _entryId(entry);
    if (id == null) return null;

    final title = _childText(entry, 'title')?.trim() ?? '';
    if (title.isEmpty) return null;

    // En el feed OPDS, <content> lleva el nombre del autor.
    final author = _childText(entry, 'content')?.trim() ?? '';

    return GutenbergBookResult(
      id: id,
      title: title,
      authors: author.isEmpty ? const [] : [author],
      coverUrl: coverUrlForId(id),
      epubUrl: epubUrlForId(id),
    );
  }

  /// El `<id>` de la entrada es `https://www.gutenberg.org/ebooks/{id}.opds`.
  int? _entryId(XmlElement entry) {
    final idText = _childText(entry, 'id') ?? '';
    final match = RegExp(r'/ebooks/(\d+)').firstMatch(idText);
    if (match != null) return int.tryParse(match.group(1)!);
    // Respaldo: enlace rel="subsection" con href="/ebooks/{id}.opds".
    for (final link
        in entry.descendants.whereType<XmlElement>().where(
          (e) => e.name.local == 'link',
        )) {
      if (link.getAttribute('rel') == 'subsection') {
        final href = link.getAttribute('href') ?? '';
        final m = RegExp(r'/ebooks/(\d+)').firstMatch(href);
        if (m != null) return int.tryParse(m.group(1)!);
      }
    }
    return null;
  }

  String? _childText(XmlElement parent, String localName) {
    for (final child in parent.childElements) {
      if (child.name.local == localName) return child.innerText;
    }
    return null;
  }
}
