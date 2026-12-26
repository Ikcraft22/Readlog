/// Tipo de fuente de libros gratuitos.
///
/// - [api]: la app tiene un adaptador propio (Gutenberg, Open Library,
///   Internet Archive) y puede descargar el EPUB directamente.
/// - [site]: no hay API; la búsqueda se hace con `site:<dominio> <título>`
///   en Google (Custom Search si hay credenciales, si no en el navegador).
enum BookSourceKind { api, site }

/// Una fuente de libros que aparece en el buscador de la app y en
/// Configuración → Fuentes de libros.
class BookSource {
  const BookSource({
    required this.id,
    required this.name,
    required this.domain,
    required this.kind,
    this.enabled = true,
    this.isCustom = false,
  });

  /// Identificador estable. Las fuentes predefinidas usan ids fijos
  /// (`gutenberg`, `openlibrary`, `archive`) que el buscador resuelve
  /// a su adaptador; las personalizadas usan un uuid.
  final String id;
  final String name;

  /// Dominio usado en la búsqueda web `site:<dominio> <título>`.
  final String domain;
  final BookSourceKind kind;
  final bool enabled;

  /// Las fuentes personalizadas se pueden borrar; las predefinidas solo
  /// se activan o desactivan.
  final bool isCustom;

  static const gutenberg = BookSource(
    id: 'gutenberg',
    name: 'Project Gutenberg',
    domain: 'gutenberg.org',
    kind: BookSourceKind.api,
  );

  static const openLibrary = BookSource(
    id: 'openlibrary',
    name: 'Open Library',
    domain: 'openlibrary.org',
    kind: BookSourceKind.api,
  );

  static const internetArchive = BookSource(
    id: 'archive',
    name: 'Internet Archive',
    domain: 'archive.org',
    kind: BookSourceKind.api,
  );

  /// Fuentes que trae la app de fábrica.
  static const List<BookSource> defaultList = [
    gutenberg,
    openLibrary,
    internetArchive,
  ];

  static List<BookSource> defaults() => defaultList;

  BookSource copyWith({
    String? name,
    String? domain,
    BookSourceKind? kind,
    bool? enabled,
    bool? isCustom,
  }) {
    return BookSource(
      id: id,
      name: name ?? this.name,
      domain: domain ?? this.domain,
      kind: kind ?? this.kind,
      enabled: enabled ?? this.enabled,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'domain': domain,
    'kind': kind.name,
    'enabled': enabled,
    'isCustom': isCustom,
  };

  factory BookSource.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String?;
    return BookSource(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      domain: json['domain'] as String? ?? '',
      kind: kind == 'api' ? BookSourceKind.api : BookSourceKind.site,
      enabled: json['enabled'] as bool? ?? true,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}
