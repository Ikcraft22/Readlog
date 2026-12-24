import 'dart:convert';

/// Ajustes del lector de ebooks guardados por libro en
/// `Book.ebookReaderPrefsJson`. Si el campo es null o no parsea, el lector
/// usa los ajustes globales de `AppSettings`.
class EbookReaderPrefs {
  const EbookReaderPrefs({
    required this.fontScale,
    required this.lineHeight,
    required this.theme,
  });

  /// Multiplicador del tamaño de letra (1.0 = base).
  final double fontScale;

  /// Interlineado como multiplicador (1.5 = 1.5×).
  final double lineHeight;

  /// `light`, `sepia` u `dark`.
  final String theme;

  static const double minFontScale = 0.8;
  static const double maxFontScale = 2.0;
  static const double minLineHeight = 1.2;
  static const double maxLineHeight = 2.2;

  static const List<String> themes = ['light', 'sepia', 'dark'];

  factory EbookReaderPrefs.fromJson(Map<String, dynamic> json) =>
      EbookReaderPrefs(
        fontScale: (json['fontScale'] as num?)?.toDouble() ?? 1.0,
        lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.5,
        theme: json['theme'] as String? ?? 'sepia',
      );

  /// Parsea el JSON guardado en el libro; null si no hay o es inválido.
  static EbookReaderPrefs? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return EbookReaderPrefs.fromJson(decoded);
    } on FormatException {
      return null;
    }
  }

  String toJsonString() => jsonEncode({
    'fontScale': fontScale,
    'lineHeight': lineHeight,
    'theme': theme,
  });

  EbookReaderPrefs copyWith({
    double? fontScale,
    double? lineHeight,
    String? theme,
  }) => EbookReaderPrefs(
    fontScale: fontScale ?? this.fontScale,
    lineHeight: lineHeight ?? this.lineHeight,
    theme: theme ?? this.theme,
  );
}
