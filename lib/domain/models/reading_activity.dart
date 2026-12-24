/// Lectura o relectura individual de un libro.
class BookRead {
  const BookRead({
    required this.id,
    required this.bookId,
    required this.readNumber,
    required this.status,
    this.startedAt,
    this.finishedAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String bookId;
  final int readNumber;
  final String status; // reading | finished | abandoned
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  BookRead copyWith({
    String? id,
    String? bookId,
    int? readNumber,
    String? status,
    DateTime? startedAt,
    DateTime? finishedAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return BookRead(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      readNumber: readNumber ?? this.readNumber,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'readNumber': readNumber,
    'status': status,
    'startedAt': startedAt?.toUtc().toIso8601String(),
    'finishedAt': finishedAt?.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory BookRead.fromJson(Map<String, dynamic> json) => BookRead(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    readNumber: (json['readNumber'] as num).toInt(),
    status: json['status'] as String,
    startedAt: json['startedAt'] != null
        ? DateTime.parse(json['startedAt'] as String)
        : null,
    finishedAt: json['finishedAt'] != null
        ? DateTime.parse(json['finishedAt'] as String)
        : null,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

/// Sesión cronometrada o entrada manual de lectura/escucha.
class ReadingSession {
  const ReadingSession({
    required this.id,
    required this.bookId,
    this.bookReadId,
    required this.startedAt,
    this.endedAt,
    required this.durationMinutes,
    required this.pagesRead,
    this.chaptersRead = 0,
    this.startPage,
    this.endPage,
    this.isListening = false,
    this.note,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String bookId;
  final String? bookReadId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int durationMinutes;
  final int pagesRead;
  final int chaptersRead;
  final int? startPage;
  final int? endPage;
  final bool isListening;
  final String? note;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ReadingSession copyWith({
    String? id,
    String? bookId,
    String? bookReadId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationMinutes,
    int? pagesRead,
    int? chaptersRead,
    int? startPage,
    int? endPage,
    bool? isListening,
    String? note,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return ReadingSession(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      bookReadId: bookReadId ?? this.bookReadId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      pagesRead: pagesRead ?? this.pagesRead,
      chaptersRead: chaptersRead ?? this.chaptersRead,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      isListening: isListening ?? this.isListening,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'bookReadId': bookReadId,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt?.toUtc().toIso8601String(),
    'durationMinutes': durationMinutes,
    'pagesRead': pagesRead,
    'chaptersRead': chaptersRead,
    'startPage': startPage,
    'endPage': endPage,
    'isListening': isListening,
    'note': note,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory ReadingSession.fromJson(Map<String, dynamic> json) => ReadingSession(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    bookReadId: json['bookReadId'] as String?,
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: json['endedAt'] != null
        ? DateTime.parse(json['endedAt'] as String)
        : null,
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    pagesRead: (json['pagesRead'] as num?)?.toInt() ?? 0,
    chaptersRead: (json['chaptersRead'] as num?)?.toInt() ?? 0,
    startPage: (json['startPage'] as num?)?.toInt(),
    endPage: (json['endPage'] as num?)?.toInt(),
    isListening: json['isListening'] as bool? ?? false,
    note: json['note'] as String?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

enum QuoteNoteKind {
  quote('quote', 'Cita'),
  note('note', 'Nota');

  const QuoteNoteKind(this.code, this.label);
  final String code;
  final String label;

  static QuoteNoteKind fromCode(String? code) =>
      code == 'note' ? QuoteNoteKind.note : QuoteNoteKind.quote;
}

class QuoteNote {
  const QuoteNote({
    required this.id,
    required this.bookId,
    required this.content,
    this.pageNumber,
    this.chapterIndex,
    this.kind = QuoteNoteKind.quote,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String bookId;
  final String content;
  final int? pageNumber;

  /// Índice de capítulo para citas tomadas desde el lector de ebooks.
  final int? chapterIndex;
  final QuoteNoteKind kind;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  QuoteNote copyWith({
    String? id,
    String? bookId,
    String? content,
    int? pageNumber,
    int? chapterIndex,
    QuoteNoteKind? kind,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return QuoteNote(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      content: content ?? this.content,
      pageNumber: pageNumber ?? this.pageNumber,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      kind: kind ?? this.kind,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'content': content,
    'pageNumber': pageNumber,
    'chapterIndex': chapterIndex,
    'kind': kind.code,
    'isFavorite': isFavorite,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory QuoteNote.fromJson(Map<String, dynamic> json) => QuoteNote(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    content: json['content'] as String,
    pageNumber: (json['pageNumber'] as num?)?.toInt(),
    chapterIndex: (json['chapterIndex'] as num?)?.toInt(),
    kind: QuoteNoteKind.fromCode(json['kind'] as String?),
    isFavorite: json['isFavorite'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

/// Posición guardada dentro de un ebook (capítulo + fracción de scroll).
class EbookBookmark {
  const EbookBookmark({
    required this.id,
    required this.bookId,
    required this.chapterIndex,
    this.scrollFraction = 0,
    this.label,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String bookId;
  final int chapterIndex;
  final double scrollFraction;
  final String? label;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  EbookBookmark copyWith({
    String? id,
    String? bookId,
    int? chapterIndex,
    double? scrollFraction,
    String? label,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return EbookBookmark(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      scrollFraction: scrollFraction ?? this.scrollFraction,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'chapterIndex': chapterIndex,
    'scrollFraction': scrollFraction,
    'label': label,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory EbookBookmark.fromJson(Map<String, dynamic> json) => EbookBookmark(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    chapterIndex: (json['chapterIndex'] as num).toInt(),
    scrollFraction: (json['scrollFraction'] as num?)?.toDouble() ?? 0,
    label: json['label'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

enum PurchaseKind {
  purchase('purchase', 'Compra'),
  loan('loan', 'Préstamo'),
  gift('gift', 'Regalo');

  const PurchaseKind(this.code, this.label);
  final String code;
  final String label;

  static PurchaseKind fromCode(String? code) => PurchaseKind.values.firstWhere(
    (k) => k.code == code,
    orElse: () => PurchaseKind.purchase,
  );
}

class PurchaseRecord {
  const PurchaseRecord({
    required this.id,
    required this.bookId,
    this.kind = PurchaseKind.purchase,
    this.price,
    this.currency = 'COP',
    this.storeOrPerson,
    required this.date,
    this.notes,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String bookId;
  final PurchaseKind kind;
  final double? price;
  final String currency;
  final String? storeOrPerson;
  final DateTime date;
  final String? notes;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  PurchaseRecord copyWith({
    String? id,
    String? bookId,
    PurchaseKind? kind,
    double? price,
    String? currency,
    String? storeOrPerson,
    DateTime? date,
    String? notes,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return PurchaseRecord(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      kind: kind ?? this.kind,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      storeOrPerson: storeOrPerson ?? this.storeOrPerson,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'kind': kind.code,
    'price': price,
    'currency': currency,
    'storeOrPerson': storeOrPerson,
    'date': date.toUtc().toIso8601String(),
    'notes': notes,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory PurchaseRecord.fromJson(Map<String, dynamic> json) => PurchaseRecord(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    kind: PurchaseKind.fromCode(json['kind'] as String?),
    price: (json['price'] as num?)?.toDouble(),
    currency: json['currency'] as String? ?? 'COP',
    storeOrPerson: json['storeOrPerson'] as String?,
    date: DateTime.parse(json['date'] as String),
    notes: json['notes'] as String?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

class BookSeries {
  const BookSeries({
    required this.id,
    required this.name,
    this.description,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final String? description;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory BookSeries.fromJson(Map<String, dynamic> json) => BookSeries(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}
