import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Localiza y descarga EPUBs alojados en archive.org.
///
/// Open Library y las fichas de Internet Archive no sirven el EPUB
/// directamente: hay que consultar `metadata/{id}` y elegir el archivo
/// `.epub` de la lista de ficheros.
class ArchiveOrgService {
  ArchiveOrgService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _base = 'archive.org';

  /// Devuelve la URL de descarga del mejor EPUB del identificador, o null
  /// si el objeto no tiene ningún `.epub` accesible.
  Future<String?> epubDownloadUrl(String identifier) async {
    final uri = Uri.https(_base, '/metadata/$identifier');
    final response = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    final files = decoded['files'];
    if (files is! List) return null;

    final epubs = <String>[];
    for (final file in files) {
      if (file is! Map<String, dynamic>) continue;
      final name = file['name'];
      if (name is! String) continue;
      if (name.toLowerCase().endsWith('.epub')) epubs.add(name);
    }
    if (epubs.isEmpty) return null;

    // Preferencia: `{id}.epub`, luego `{id}_epub.epub`, luego el primero.
    epubs.sort((a, b) => _score(a, identifier).compareTo(_score(b, identifier)));
    final name = epubs.first;
    return Uri.https(
      _base,
      '/download/$identifier/${Uri.encodeComponent(name)}',
    ).toString();
  }

  int _score(String name, String identifier) {
    final lower = name.toLowerCase();
    final id = identifier.toLowerCase();
    if (lower == '$id.epub') return 0;
    if (lower == '${id}_epub.epub') return 1;
    if (lower.contains('_epub')) return 2;
    return 3;
  }

  /// Descarga el EPUB del identificador como bytes.
  Future<Uint8List> downloadEpub(String identifier) async {
    final url = await epubDownloadUrl(identifier);
    if (url == null) {
      throw const FormatException('El libro no tiene EPUB en archive.org');
    }
    // Los EPUB pueden ser de varios MB: margen amplio pero acotado.
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 120));
    if (response.statusCode == 429) {
      throw const FormatException('archive.org limitó la petición (429)');
    }
    if (response.statusCode != 200) {
      throw FormatException(
        'No se pudo descargar el EPUB (${response.statusCode})',
      );
    }
    return response.bodyBytes;
  }
}
