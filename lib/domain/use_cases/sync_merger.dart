import '../models/book.dart';
import '../models/goal_and_profile.dart';
import '../models/reading_activity.dart';
import '../models/shelf.dart';

class CatalogGenreEntry {
  const CatalogGenreEntry({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final int sortOrder;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sortOrder': sortOrder,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory CatalogGenreEntry.fromJson(Map<String, dynamic> json) =>
      CatalogGenreEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.parse(json['deletedAt'] as String),
      );
}

class CatalogTagEntry {
  const CatalogTagEntry({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final int colorHex;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorHex': colorHex,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory CatalogTagEntry.fromJson(Map<String, dynamic> json) =>
      CatalogTagEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF6C8EF5,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.parse(json['deletedAt'] as String),
      );
}

/// Snapshot completo sincronizable con Google Drive (appDataFolder).
class SyncSnapshot {
  const SyncSnapshot({
    this.schemaVersion = 1,
    required this.exportedAt,
    required this.deviceId,
    this.profile,
    this.settings,
    this.shelves = const [],
    this.books = const [],
    this.bookReads = const [],
    this.sessions = const [],
    this.quotes = const [],
    this.purchases = const [],
    this.decorations = const [],
    this.goals = const [],
    this.series = const [],
    this.genres = const [],
    this.tags = const [],
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final String deviceId;
  final UserProfile? profile;
  final AppSettings? settings;
  final List<Shelf> shelves;
  final List<Book> books;
  final List<BookRead> bookReads;
  final List<ReadingSession> sessions;
  final List<QuoteNote> quotes;
  final List<PurchaseRecord> purchases;
  final List<ShelfDecoration> decorations;
  final List<ReadingGoal> goals;
  final List<BookSeries> series;
  final List<CatalogGenreEntry> genres;
  final List<CatalogTagEntry> tags;

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'deviceId': deviceId,
    'profile': profile?.toJson(),
    'settings': settings?.toJson(),
    'shelves': shelves.map((e) => e.toJson()).toList(),
    'books': books.map((e) => e.toJson()).toList(),
    'bookReads': bookReads.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'quotes': quotes.map((e) => e.toJson()).toList(),
    'purchases': purchases.map((e) => e.toJson()).toList(),
    'decorations': decorations.map((e) => e.toJson()).toList(),
    'goals': goals.map((e) => e.toJson()).toList(),
    'series': series.map((e) => e.toJson()).toList(),
    'genres': genres.map((e) => e.toJson()).toList(),
    'tags': tags.map((e) => e.toJson()).toList(),
  };

  factory SyncSnapshot.fromJson(Map<String, dynamic> json) => SyncSnapshot(
    schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
    exportedAt: DateTime.parse(json['exportedAt'] as String),
    deviceId: json['deviceId'] as String? ?? 'unknown',
    profile: json['profile'] != null
        ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
        : null,
    settings: json['settings'] != null
        ? AppSettings.fromJson(json['settings'] as Map<String, dynamic>)
        : null,
    shelves: (json['shelves'] as List<dynamic>? ?? const [])
        .map((e) => Shelf.fromJson(e as Map<String, dynamic>))
        .toList(),
    books: (json['books'] as List<dynamic>? ?? const [])
        .map((e) => Book.fromJson(e as Map<String, dynamic>))
        .toList(),
    bookReads: (json['bookReads'] as List<dynamic>? ?? const [])
        .map((e) => BookRead.fromJson(e as Map<String, dynamic>))
        .toList(),
    sessions: (json['sessions'] as List<dynamic>? ?? const [])
        .map((e) => ReadingSession.fromJson(e as Map<String, dynamic>))
        .toList(),
    quotes: (json['quotes'] as List<dynamic>? ?? const [])
        .map((e) => QuoteNote.fromJson(e as Map<String, dynamic>))
        .toList(),
    purchases: (json['purchases'] as List<dynamic>? ?? const [])
        .map((e) => PurchaseRecord.fromJson(e as Map<String, dynamic>))
        .toList(),
    decorations: (json['decorations'] as List<dynamic>? ?? const [])
        .map((e) => ShelfDecoration.fromJson(e as Map<String, dynamic>))
        .toList(),
    goals: (json['goals'] as List<dynamic>? ?? const [])
        .map((e) => ReadingGoal.fromJson(e as Map<String, dynamic>))
        .toList(),
    series: (json['series'] as List<dynamic>? ?? const [])
        .map((e) => BookSeries.fromJson(e as Map<String, dynamic>))
        .toList(),
    genres: (json['genres'] as List<dynamic>? ?? const [])
        .map((e) => CatalogGenreEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    tags: (json['tags'] as List<dynamic>? ?? const [])
        .map((e) => CatalogTagEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

/// Merge determinista por entidad usando Last-Write-Wins (UTC updatedAt) y tombstones.
class SyncMerger {
  const SyncMerger._();

  static SyncSnapshot merge({
    required SyncSnapshot local,
    required SyncSnapshot remote,
  }) {
    final useRemotePrefs = remote.exportedAt.isAfter(local.exportedAt);

    return SyncSnapshot(
      schemaVersion: local.schemaVersion,
      exportedAt: DateTime.now().toUtc(),
      deviceId: local.deviceId,
      profile:
          (useRemotePrefs ? remote.profile : local.profile) ??
          local.profile ??
          remote.profile,
      settings:
          (useRemotePrefs ? remote.settings : local.settings) ??
          local.settings ??
          remote.settings,
      shelves: _mergeList(
        local.shelves,
        remote.shelves,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      books: _mergeList(
        local.books,
        remote.books,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      bookReads: _mergeList(
        local.bookReads,
        remote.bookReads,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      sessions: _mergeList(
        local.sessions,
        remote.sessions,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      quotes: _mergeList(
        local.quotes,
        remote.quotes,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      purchases: _mergeList(
        local.purchases,
        remote.purchases,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      decorations: _mergeList(
        local.decorations,
        remote.decorations,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      goals: _mergeList(
        local.goals,
        remote.goals,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      series: _mergeList(
        local.series,
        remote.series,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      genres: _mergeList(
        local.genres,
        remote.genres,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      tags: _mergeList(
        local.tags,
        remote.tags,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
    );
  }

  static List<T> _mergeList<T>(
    List<T> local,
    List<T> remote, {
    required String Function(T item) idOf,
    required DateTime Function(T item) updatedAtOf,
  }) {
    final map = <String, T>{for (final item in local) idOf(item): item};
    for (final r in remote) {
      final id = idOf(r);
      final existing = map[id];
      if (existing == null) {
        map[id] = r;
      } else {
        final rTime = updatedAtOf(r).toUtc();
        final lTime = updatedAtOf(existing).toUtc();
        if (rTime.isAfter(lTime)) {
          map[id] = r;
        }
      }
    }
    return map.values.toList();
  }
}
