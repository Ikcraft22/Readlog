import 'dart:convert';

/// Formatos físicos y digitales soportados para un libro.
enum BookFormat {
  hardcover('hardcover', 'Tapa dura'),
  paperback('paperback', 'Tapa blanda'),
  ebook('ebook', 'Libro electrónico'),
  audiobook('audiobook', 'Audiolibro'),
  mixed('mixed', 'Mixto'),
  other('other', 'Otro');

  const BookFormat(this.code, this.label);
  final String code;
  final String label;

  static BookFormat fromCode(String? code) {
    return BookFormat.values.firstWhere(
      (f) => f.code == code,
      orElse: () => BookFormat.paperback,
    );
  }
}

/// Slugs de estantes del sistema.
enum ShelfSlug {
  reading('reading', 'Leyendo'),
  toRead('to_read', 'Por Leer'),
  wishlist('wishlist', 'Lista de Deseos'),
  finished('finished', 'Terminado'),
  abandoned('abandoned', 'Abandonado'),
  custom('custom', 'Personalizado');

  const ShelfSlug(this.code, this.defaultName);
  final String code;
  final String defaultName;

  static ShelfSlug fromCode(String? code) {
    return ShelfSlug.values.firstWhere(
      (s) => s.code == code,
      orElse: () => ShelfSlug.custom,
    );
  }
}

/// Modelo inmutable de un libro en la biblioteca local.
class Book {
  const Book({
    required this.id,
    required this.title,
    this.subtitle,
    this.authors = const [],
    this.isbn10,
    this.isbn13,
    this.publisher,
    this.publishedDate,
    this.pageCount,
    this.chaptersTotal,
    this.languageCode,
    this.description,
    this.review,
    this.coverUrl,
    this.localCoverPath,
    this.localSpinePath,
    this.spineColorHex,
    this.format = BookFormat.paperback,
    this.seriesId,
    this.seriesName,
    this.seriesIndex,
    this.rating,
    this.averageExternalRating,
    this.isFavorite = false,
    this.isPrivate = false,
    required this.shelfId,
    this.manualOrder = 0,
    this.stackGroupId,
    this.currentPage = 0,
    this.currentDurationMinutes = 0,
    this.startedAt,
    this.finishedAt,
    this.lastReadAt,
    this.ebookPath,
    this.pdfPath,
    this.ebookChapterIndex,
    this.ebookPositionCfi,
    this.ebookReaderPrefsJson,
    this.genres = const [],
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String title;
  final String? subtitle;
  final List<String> authors;
  final String? isbn10;
  final String? isbn13;
  final String? publisher;
  final String? publishedDate;
  final int? pageCount;
  final int? chaptersTotal;
  final String? languageCode;
  final String? description;
  final String? review;
  final String? coverUrl;
  final String? localCoverPath;
  final String? localSpinePath;
  final int? spineColorHex;
  final BookFormat format;
  final String? seriesId;
  final String? seriesName;
  final double? seriesIndex;
  final double? rating;
  final double? averageExternalRating;
  final bool isFavorite;
  final bool isPrivate;
  final String shelfId;
  final int manualOrder;
  final String? stackGroupId;
  final int currentPage;
  final int currentDurationMinutes;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? lastReadAt;
  final String? ebookPath;
  final String? pdfPath;
  final int? ebookChapterIndex;
  final String? ebookPositionCfi;
  final String? ebookReaderPrefsJson;
  final List<String> genres;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  String get primaryAuthor =>
      authors.isEmpty ? 'Autor desconocido' : authors.join(', ');

  String? get bestIsbn =>
      (isbn13 != null && isbn13!.isNotEmpty) ? isbn13 : isbn10;

  double get progressFraction {
    // Ebook con lectura empezada: progreso por capítulos + scroll.
    if (ebookPath != null &&
        ebookChapterIndex != null &&
        chaptersTotal != null &&
        chaptersTotal! > 0) {
      final chapter = ebookChapterIndex!.clamp(0, chaptersTotal! - 1);
      return ((chapter + ebookScrollFraction) / chaptersTotal!).clamp(0.0, 1.0);
    }
    if (pageCount == null || pageCount! <= 0) return 0;
    return (currentPage / pageCount!).clamp(0.0, 1.0);
  }

  /// Fracción de scroll (0–1) dentro del capítulo actual del ebook.
  /// `ebookPositionCfi` guarda un JSON `{"scroll": x}` (extensible a CFI).
  double get ebookScrollFraction {
    final raw = ebookPositionCfi;
    if (raw == null) return 0;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return ((decoded['scroll'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0);
      }
    } on FormatException {
      // Posición de un formato anterior o corrupta: se empieza arriba.
    }
    return 0;
  }

  int get progressPercent => (progressFraction * 100).round();

  Book copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool clearSubtitle = false,
    List<String>? authors,
    String? isbn10,
    String? isbn13,
    String? publisher,
    String? publishedDate,
    int? pageCount,
    bool clearPageCount = false,
    int? chaptersTotal,
    bool clearChaptersTotal = false,
    String? languageCode,
    String? description,
    String? review,
    bool clearReview = false,
    String? coverUrl,
    String? localCoverPath,
    bool clearLocalCoverPath = false,
    String? localSpinePath,
    bool clearLocalSpinePath = false,
    int? spineColorHex,
    BookFormat? format,
    String? seriesId,
    bool clearSeries = false,
    String? seriesName,
    double? seriesIndex,
    double? rating,
    bool clearRating = false,
    double? averageExternalRating,
    bool? isFavorite,
    bool? isPrivate,
    String? shelfId,
    int? manualOrder,
    String? stackGroupId,
    bool clearStackGroup = false,
    int? currentPage,
    int? currentDurationMinutes,
    DateTime? startedAt,
    bool clearStartedAt = false,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
    DateTime? lastReadAt,
    String? ebookPath,
    bool clearEbookPath = false,
    String? pdfPath,
    bool clearPdfPath = false,
    int? ebookChapterIndex,
    bool clearEbookChapterIndex = false,
    String? ebookPositionCfi,
    bool clearEbookPositionCfi = false,
    String? ebookReaderPrefsJson,
    bool clearEbookReaderPrefsJson = false,
    List<String>? genres,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: clearSubtitle ? null : (subtitle ?? this.subtitle),
      authors: authors ?? this.authors,
      isbn10: isbn10 ?? this.isbn10,
      isbn13: isbn13 ?? this.isbn13,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      pageCount: clearPageCount ? null : (pageCount ?? this.pageCount),
      chaptersTotal: clearChaptersTotal
          ? null
          : (chaptersTotal ?? this.chaptersTotal),
      languageCode: languageCode ?? this.languageCode,
      description: description ?? this.description,
      review: clearReview ? null : (review ?? this.review),
      coverUrl: coverUrl ?? this.coverUrl,
      localCoverPath: clearLocalCoverPath
          ? null
          : (localCoverPath ?? this.localCoverPath),
      localSpinePath: clearLocalSpinePath
          ? null
          : (localSpinePath ?? this.localSpinePath),
      spineColorHex: spineColorHex ?? this.spineColorHex,
      format: format ?? this.format,
      seriesId: clearSeries ? null : (seriesId ?? this.seriesId),
      seriesName: clearSeries ? null : (seriesName ?? this.seriesName),
      seriesIndex: clearSeries ? null : (seriesIndex ?? this.seriesIndex),
      rating: clearRating ? null : (rating ?? this.rating),
      averageExternalRating:
          averageExternalRating ?? this.averageExternalRating,
      isFavorite: isFavorite ?? this.isFavorite,
      isPrivate: isPrivate ?? this.isPrivate,
      shelfId: shelfId ?? this.shelfId,
      manualOrder: manualOrder ?? this.manualOrder,
      stackGroupId: clearStackGroup
          ? null
          : (stackGroupId ?? this.stackGroupId),
      currentPage: currentPage ?? this.currentPage,
      currentDurationMinutes:
          currentDurationMinutes ?? this.currentDurationMinutes,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      finishedAt: clearFinishedAt ? null : (finishedAt ?? this.finishedAt),
      lastReadAt: lastReadAt ?? this.lastReadAt,
      ebookPath: clearEbookPath ? null : (ebookPath ?? this.ebookPath),
      pdfPath: clearPdfPath ? null : (pdfPath ?? this.pdfPath),
      ebookChapterIndex: clearEbookChapterIndex
          ? null
          : (ebookChapterIndex ?? this.ebookChapterIndex),
      ebookPositionCfi: clearEbookPositionCfi
          ? null
          : (ebookPositionCfi ?? this.ebookPositionCfi),
      ebookReaderPrefsJson: clearEbookReaderPrefsJson
          ? null
          : (ebookReaderPrefsJson ?? this.ebookReaderPrefsJson),
      genres: genres ?? this.genres,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'authors': authors,
    'isbn10': isbn10,
    'isbn13': isbn13,
    'publisher': publisher,
    'publishedDate': publishedDate,
    'pageCount': pageCount,
    'chaptersTotal': chaptersTotal,
    'languageCode': languageCode,
    'description': description,
    'review': review,
    'coverUrl': coverUrl,
    'localCoverPath': localCoverPath,
    'localSpinePath': localSpinePath,
    'spineColorHex': spineColorHex,
    'format': format.code,
    'seriesId': seriesId,
    'seriesName': seriesName,
    'seriesIndex': seriesIndex,
    'rating': rating,
    'averageExternalRating': averageExternalRating,
    'isFavorite': isFavorite,
    'isPrivate': isPrivate,
    'shelfId': shelfId,
    'manualOrder': manualOrder,
    'stackGroupId': stackGroupId,
    'currentPage': currentPage,
    'currentDurationMinutes': currentDurationMinutes,
    'startedAt': startedAt?.toUtc().toIso8601String(),
    'finishedAt': finishedAt?.toUtc().toIso8601String(),
    'lastReadAt': lastReadAt?.toUtc().toIso8601String(),
    'ebookPath': ebookPath,
    'pdfPath': pdfPath,
    'ebookChapterIndex': ebookChapterIndex,
    'ebookPositionCfi': ebookPositionCfi,
    'ebookReaderPrefsJson': ebookReaderPrefsJson,
    'genres': genres,
    'tags': tags,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: json['id'] as String,
    title: json['title'] as String,
    subtitle: json['subtitle'] as String?,
    authors: (json['authors'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    isbn10: json['isbn10'] as String?,
    isbn13: json['isbn13'] as String?,
    publisher: json['publisher'] as String?,
    publishedDate: json['publishedDate'] as String?,
    pageCount: (json['pageCount'] as num?)?.toInt(),
    chaptersTotal: (json['chaptersTotal'] as num?)?.toInt(),
    languageCode: json['languageCode'] as String?,
    description: json['description'] as String?,
    review: json['review'] as String?,
    coverUrl: json['coverUrl'] as String?,
    localCoverPath: json['localCoverPath'] as String?,
    localSpinePath: json['localSpinePath'] as String?,
    spineColorHex: (json['spineColorHex'] as num?)?.toInt(),
    format: BookFormat.fromCode(json['format'] as String?),
    seriesId: json['seriesId'] as String?,
    seriesName: json['seriesName'] as String?,
    seriesIndex: (json['seriesIndex'] as num?)?.toDouble(),
    rating: (json['rating'] as num?)?.toDouble(),
    averageExternalRating: (json['averageExternalRating'] as num?)?.toDouble(),
    isFavorite: json['isFavorite'] as bool? ?? false,
    isPrivate: json['isPrivate'] as bool? ?? false,
    shelfId: json['shelfId'] as String,
    manualOrder: (json['manualOrder'] as num?)?.toInt() ?? 0,
    stackGroupId: json['stackGroupId'] as String?,
    currentPage: (json['currentPage'] as num?)?.toInt() ?? 0,
    currentDurationMinutes:
        (json['currentDurationMinutes'] as num?)?.toInt() ?? 0,
    startedAt: json['startedAt'] != null
        ? DateTime.parse(json['startedAt'] as String)
        : null,
    finishedAt: json['finishedAt'] != null
        ? DateTime.parse(json['finishedAt'] as String)
        : null,
    lastReadAt: json['lastReadAt'] != null
        ? DateTime.parse(json['lastReadAt'] as String)
        : null,
    ebookPath: json['ebookPath'] as String?,
    pdfPath: json['pdfPath'] as String?,
    ebookChapterIndex: (json['ebookChapterIndex'] as num?)?.toInt(),
    ebookPositionCfi: json['ebookPositionCfi'] as String?,
    ebookReaderPrefsJson: json['ebookReaderPrefsJson'] as String?,
    genres: (json['genres'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    tags: (json['tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}
