import 'dart:typed_data';

/// Resultado normalizado de una búsqueda en una fuente de libros.
///
/// Las fuentes con API (`BookSourceKind.api`) traen [downloadEpub] para
/// importar el libro; las fuentes `site:` (búsqueda web) solo tienen
/// [detailUrl] para abrir la página en el navegador.
class SourceBookResult {
  const SourceBookResult({
    required this.id,
    required this.title,
    required this.authors,
    required this.sourceId,
    this.coverUrl,
    this.detailUrl,
    this.language,
    this.downloadEpub,
  });

  /// Identificador dentro de la fuente (no único entre fuentes).
  final String id;
  final String title;
  final List<String> authors;

  /// Id de la [BookSource] que lo devolvió.
  final String sourceId;
  final String? coverUrl;
  final String? detailUrl;
  final String? language;

  /// Descarga el EPUB del resultado; null en resultados de búsqueda web.
  final Future<Uint8List> Function()? downloadEpub;

  bool get canDownload => downloadEpub != null;
}
