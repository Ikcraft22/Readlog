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
    this.profileUpdatedAt,
    this.settings,
    this.settingsUpdatedAt,
    this.shelves = const [],
    this.books = const [],
    this.bookReads = const [],
    this.sessions = const [],
    this.quotes = const [],
    this.bookmarks = const [],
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
  final DateTime? profileUpdatedAt;
  final AppSettings? settings;
  final DateTime? settingsUpdatedAt;
  final List<Shelf> shelves;
  final List<Book> books;
  final List<BookRead> bookReads;
  final List<ReadingSession> sessions;
  final List<QuoteNote> quotes;
  final List<EbookBookmark> bookmarks;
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
    'profileUpdatedAt': profileUpdatedAt?.toUtc().toIso8601String(),
    'settings': settings?.toJson(),
    'settingsUpdatedAt': settingsUpdatedAt?.toUtc().toIso8601String(),
    'shelves': shelves.map((e) => e.toJson()).toList(),
    'books': books.map((e) => e.toJson()).toList(),
    'bookReads': bookReads.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'quotes': quotes.map((e) => e.toJson()).toList(),
    'bookmarks': bookmarks.map((e) => e.toJson()).toList(),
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
    profileUpdatedAt: json['profileUpdatedAt'] == null
        ? null
        : DateTime.parse(json['profileUpdatedAt'] as String),
    settings: json['settings'] != null
        ? AppSettings.fromJson(json['settings'] as Map<String, dynamic>)
        : null,
    settingsUpdatedAt: json['settingsUpdatedAt'] == null
        ? null
        : DateTime.parse(json['settingsUpdatedAt'] as String),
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
    bookmarks: (json['bookmarks'] as List<dynamic>? ?? const [])
        .map((e) => EbookBookmark.fromJson(e as Map<String, dynamic>))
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
  }) => mergeAll(snapshots: [local, remote], deviceId: local.deviceId);

  static SyncSnapshot mergeAll({
    required Iterable<SyncSnapshot> snapshots,
    required String deviceId,
  }) {
    final ordered = snapshots.toList()
      ..sort((a, b) {
        final deviceOrder = a.deviceId.compareTo(b.deviceId);
        if (deviceOrder != 0) return deviceOrder;
        return a.exportedAt.compareTo(b.exportedAt);
      });
    final profile = _pickPreference(
      ordered,
      (snapshot) => snapshot.profile,
      (snapshot) => snapshot.profileUpdatedAt ?? snapshot.exportedAt,
    );
    final settings = _pickPreference(
      ordered,
      (snapshot) => snapshot.settings,
      (snapshot) => snapshot.settingsUpdatedAt ?? snapshot.exportedAt,
    );
    return SyncSnapshot(
      schemaVersion: ordered.isEmpty
          ? 1
          : ordered
                .map((snapshot) => snapshot.schemaVersion)
                .reduce((a, b) => a > b ? a : b),
      exportedAt: DateTime.now().toUtc(),
      deviceId: deviceId,
      profile: profile?.value,
      profileUpdatedAt: profile?.updatedAt,
      settings: settings?.value,
      settingsUpdatedAt: settings?.updatedAt,
      shelves: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.shelves,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      books: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.books,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      bookReads: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.bookReads,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      sessions: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.sessions,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      quotes: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.quotes,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      bookmarks: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.bookmarks,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      purchases: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.purchases,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      decorations: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.decorations,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      goals: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.goals,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      series: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.series,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      genres: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.genres,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
      tags: _mergeSnapshotLists(
        ordered,
        (snapshot) => snapshot.tags,
        idOf: (e) => e.id,
        updatedAtOf: (e) => e.updatedAt,
      ),
    );
  }

  static ({T value, DateTime updatedAt})? _pickPreference<T>(
    List<SyncSnapshot> snapshots,
    T? Function(SyncSnapshot snapshot) valueOf,
    DateTime Function(SyncSnapshot snapshot) updatedAtOf,
  ) {
    ({T value, DateTime updatedAt, String deviceId})? winner;
    for (final snapshot in snapshots) {
      final value = valueOf(snapshot);
      if (value == null) continue;
      final updatedAt = updatedAtOf(snapshot).toUtc();
      if (winner == null ||
          updatedAt.isAfter(winner.updatedAt) ||
          updatedAt.isAtSameMomentAs(winner.updatedAt) &&
              snapshot.deviceId.compareTo(winner.deviceId) >= 0) {
        winner = (
          value: value,
          updatedAt: updatedAt,
          deviceId: snapshot.deviceId,
        );
      }
    }
    if (winner == null) return null;
    return (value: winner.value, updatedAt: winner.updatedAt);
  }

  static List<T> _mergeSnapshotLists<T>(
    List<SyncSnapshot> snapshots,
    List<T> Function(SyncSnapshot snapshot) valuesOf, {
    required String Function(T item) idOf,
    required DateTime Function(T item) updatedAtOf,
  }) {
    final winners = <String, (T, String)>{};
    for (final snapshot in snapshots) {
      for (final item in valuesOf(snapshot)) {
        final id = idOf(item);
        final existing = winners[id];
        final updatedAt = updatedAtOf(item).toUtc();
        if (existing == null) {
          winners[id] = (item, snapshot.deviceId);
          continue;
        }
        final existingUpdatedAt = updatedAtOf(existing.$1).toUtc();
        if (updatedAt.isAfter(existingUpdatedAt) ||
            updatedAt.isAtSameMomentAs(existingUpdatedAt) &&
                snapshot.deviceId.compareTo(existing.$2) >= 0) {
          winners[id] = (item, snapshot.deviceId);
        }
      }
    }
    return winners.values.map((winner) => winner.$1).toList();
  }
}
