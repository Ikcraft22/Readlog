import 'book.dart';

/// Modelo inmutable de un estante personalizable.
class Shelf {
  const Shelf({
    required this.id,
    required this.name,
    required this.slug,
    this.iconKey = 'auto_stories',
    this.colorHex = 0xFF6C8EF5,
    this.shelfBoardColorHex = 0xFF3E2C22,
    this.sortOrder = 0,
    this.isVisibleWhenEmpty = true,
    this.isHidden = false,
    this.isSystem = false,
    this.preferredSortCode,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final ShelfSlug slug;
  final String iconKey;
  final int colorHex;
  final int shelfBoardColorHex;
  final int sortOrder;
  final bool isVisibleWhenEmpty;
  final bool isHidden;
  final bool isSystem;
  final String? preferredSortCode;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Shelf copyWith({
    String? id,
    String? name,
    ShelfSlug? slug,
    String? iconKey,
    int? colorHex,
    int? shelfBoardColorHex,
    int? sortOrder,
    bool? isVisibleWhenEmpty,
    bool? isHidden,
    bool? isSystem,
    String? preferredSortCode,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Shelf(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      shelfBoardColorHex: shelfBoardColorHex ?? this.shelfBoardColorHex,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisibleWhenEmpty: isVisibleWhenEmpty ?? this.isVisibleWhenEmpty,
      isHidden: isHidden ?? this.isHidden,
      isSystem: isSystem ?? this.isSystem,
      preferredSortCode: preferredSortCode ?? this.preferredSortCode,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug.code,
    'iconKey': iconKey,
    'colorHex': colorHex,
    'shelfBoardColorHex': shelfBoardColorHex,
    'sortOrder': sortOrder,
    'isVisibleWhenEmpty': isVisibleWhenEmpty,
    'isHidden': isHidden,
    'isSystem': isSystem,
    'preferredSortCode': preferredSortCode,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory Shelf.fromJson(Map<String, dynamic> json) => Shelf(
    id: json['id'] as String,
    name: json['name'] as String,
    slug: ShelfSlug.fromCode(json['slug'] as String?),
    iconKey: json['iconKey'] as String? ?? 'auto_stories',
    colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF6C8EF5,
    shelfBoardColorHex:
        (json['shelfBoardColorHex'] as num?)?.toInt() ?? 0xFF3E2C22,
    sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    isVisibleWhenEmpty: json['isVisibleWhenEmpty'] as bool? ?? true,
    isHidden: json['isHidden'] as bool? ?? false,
    isSystem: json['isSystem'] as bool? ?? false,
    preferredSortCode: json['preferredSortCode'] as String?,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

/// Decoración colocada en un estante ("Rincones de Libro").
class ShelfDecoration {
  const ShelfDecoration({
    required this.id,
    required this.shelfId,
    required this.category,
    required this.itemKey,
    this.positionFraction = 0.8,
    this.scale = 1.0,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String shelfId;
  final String category;
  final String itemKey;
  final double positionFraction;
  final double scale;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ShelfDecoration copyWith({
    String? id,
    String? shelfId,
    String? category,
    String? itemKey,
    double? positionFraction,
    double? scale,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return ShelfDecoration(
      id: id ?? this.id,
      shelfId: shelfId ?? this.shelfId,
      category: category ?? this.category,
      itemKey: itemKey ?? this.itemKey,
      positionFraction: positionFraction ?? this.positionFraction,
      scale: scale ?? this.scale,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'shelfId': shelfId,
    'category': category,
    'itemKey': itemKey,
    'positionFraction': positionFraction,
    'scale': scale,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory ShelfDecoration.fromJson(Map<String, dynamic> json) =>
      ShelfDecoration(
        id: json['id'] as String,
        shelfId: json['shelfId'] as String,
        category: json['category'] as String,
        itemKey: json['itemKey'] as String,
        positionFraction: (json['positionFraction'] as num?)?.toDouble() ?? 0.8,
        scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        deletedAt: json['deletedAt'] != null
            ? DateTime.parse(json['deletedAt'] as String)
            : null,
      );
}
