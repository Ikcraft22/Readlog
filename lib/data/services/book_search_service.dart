import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/catalogs.dart';
import '../../domain/models/book.dart';

enum OnlineSearchSort {
  relevance('relevance', 'Relevancia'),
  newest('newest', 'Más nuevos'),
  oldest('oldest', 'Más antiguos'),
  topRated('top_rated', 'Mejor calificados');

  const OnlineSearchSort(this.code, this.label);
  final String code;
  final String label;
}

class OnlineBookResult {
  const OnlineBookResult({
    required this.externalId,
    required this.source,
    required this.title,
    this.subtitle,
    this.authors = const [],
    this.isbn10,
    this.isbn13,
    this.publisher,
    this.publishedDate,
    this.publishedYear,
    this.pageCount,
    this.languageCode,
    this.description,
    this.coverUrl,
    this.genres = const [],
    this.seriesName,
    this.averageRating,
  });

  final String externalId;
  final String source; // google_books | open_library
  final String title;
  final String? subtitle;
  final List<String> authors;
  final String? isbn10;
  final String? isbn13;
  final String? publisher;
  final String? publishedDate;
  final int? publishedYear;
  final int? pageCount;
  final String? languageCode;
  final String? description;
  final String? coverUrl;
  final List<String> genres;
  final String? seriesName;
  final double? averageRating;

  String get primaryAuthor =>
      authors.isEmpty ? 'Autor desconocido' : authors.join(', ');

  String? get bestIsbn =>
      (isbn13 != null && isbn13!.isNotEmpty) ? isbn13 : isbn10;

  Book toBook({
    required String id,
    required String shelfId,
    BookFormat format = BookFormat.paperback,
    DateTime? now,
  }) {
    final ts = (now ?? DateTime.now()).toUtc();
    return Book(
      id: id,
      title: title,
      subtitle: subtitle,
      authors: authors,
      isbn10: isbn10,
      isbn13: isbn13,
      publisher: publisher,
      publishedDate: publishedDate,
      pageCount: pageCount,
      languageCode: languageCode,
      description: description,
      coverUrl: coverUrl,
      format: format,
      seriesName: seriesName,
      averageExternalRating: averageRating,
      shelfId: shelfId,
      genres: genres,
      createdAt: ts,
      updatedAt: ts,
    );
  }
}

class RecommendationShelf {
  const RecommendationShelf({
    required this.title,
    required this.subtitle,
    required this.books,
    this.note,
  });

  final String title;
  final String subtitle;
  final List<OnlineBookResult> books;
  final String? note;
}

class RecommendationsResult {
  const RecommendationsResult({required this.shelves, this.warning});

  final List<RecommendationShelf> shelves;
  final String? warning;
}

class CatalogRateLimitException implements Exception {
  const CatalogRateLimitException(this.catalog);

  final String catalog;

  String get userMessage =>
      'Se alcanzó el límite temporal de consultas de $catalog. '
      'Espera un momento o configura una clave opcional de Google Books.';

  @override
  String toString() => userMessage;
}

class BookSearchService {
  BookSearchService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<OnlineBookResult?> lookupByIsbn(
    String rawIsbn, {
    String googleApiKey = '',
  }) async {
    final cleanIsbn = rawIsbn.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (cleanIsbn.isEmpty) return null;

    List<OnlineBookResult> googleResults = [];
    try {
      googleResults = await searchGoogleBooks(
        'isbn:$cleanIsbn',
        apiKey: googleApiKey,
        maxResults: 5,
      );
    } on CatalogRateLimitException {
      // Try the fallback catalog before surfacing a rate limit.
    }
    if (googleResults.isNotEmpty) return googleResults.first;

    final olResults = await searchOpenLibrary(cleanIsbn, limit: 5);
    if (olResults.isNotEmpty) return olResults.first;

    return null;
  }

  Future<List<OnlineBookResult>> searchBooks({
    required String query,
    String? authorFilter,
    String? titleFilter,
    String? isbnFilter,
    String? languageFilter,
    int? yearFrom,
    int? yearTo,
    String? genreFilter,
    OnlineSearchSort sort = OnlineSearchSort.relevance,
    String googleApiKey = '',
  }) async {
    final parts = <String>[];
    if (query.trim().isNotEmpty) parts.add(query.trim());
    if (titleFilter != null && titleFilter.trim().isNotEmpty) {
      parts.add('intitle:${titleFilter.trim()}');
    }
    if (authorFilter != null && authorFilter.trim().isNotEmpty) {
      parts.add('inauthor:${authorFilter.trim()}');
    }
    if (isbnFilter != null && isbnFilter.trim().isNotEmpty) {
      parts.add('isbn:${isbnFilter.trim()}');
    }
    if (genreFilter != null && genreFilter.trim().isNotEmpty) {
      parts.add('subject:${genreFilter.trim()}');
    }
    final builtQuery = parts.join(' ').trim();
    if (builtQuery.isEmpty) return [];

    var results = <OnlineBookResult>[];
    // Open Library se pide en paralelo: solo se usa si Google no devuelve
    // nada, así el peor caso baja de ~20 s a ~10 s.
    final openLibraryFuture = searchOpenLibrary(
      query.trim().isNotEmpty ? query : builtQuery,
    );
    try {
      results = await searchGoogleBooks(
        builtQuery,
        apiKey: googleApiKey,
        languageRestrict: languageFilter,
        orderBy: sort == OnlineSearchSort.newest ? 'newest' : 'relevance',
        maxResults: 25,
      );
    } on CatalogRateLimitException {
      // Try the fallback catalog before surfacing a rate limit.
    }

    if (results.isEmpty) {
      results = await openLibraryFuture;
    } else {
      // Google ganó: el resultado de OL no se usa, pero hay que escuchar
      // su error para que no quede una excepción async sin manejar.
      unawaited(openLibraryFuture.catchError((_) => <OnlineBookResult>[]));
    }

    var filtered = results.where((b) {
      if (languageFilter != null &&
          languageFilter.isNotEmpty &&
          b.languageCode != null &&
          b.languageCode!.toLowerCase() != languageFilter.toLowerCase()) {
        return false;
      }
      if (yearFrom != null &&
          b.publishedYear != null &&
          b.publishedYear! < yearFrom) {
        return false;
      }
      if (yearTo != null &&
          b.publishedYear != null &&
          b.publishedYear! > yearTo) {
        return false;
      }
      if (genreFilter != null && genreFilter.isNotEmpty) {
        final target = genreFilter.toLowerCase();
        final hasGenre = b.genres.any((g) => g.toLowerCase().contains(target));
        if (!hasGenre && b.genres.isNotEmpty) return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case OnlineSearchSort.relevance:
        break;
      case OnlineSearchSort.newest:
        filtered.sort(
          (a, b) => (b.publishedYear ?? 0).compareTo(a.publishedYear ?? 0),
        );
      case OnlineSearchSort.oldest:
        filtered.sort(
          (a, b) =>
              (a.publishedYear ?? 9999).compareTo(b.publishedYear ?? 9999),
        );
      case OnlineSearchSort.topRated:
        filtered.sort(
          (a, b) => (b.averageRating ?? 0).compareTo(a.averageRating ?? 0),
        );
    }
    return filtered;
  }

  Future<List<OnlineBookResult>> searchGoogleBooks(
    String query, {
    String apiKey = '',
    String? languageRestrict,
    String orderBy = 'relevance',
    int maxResults = 20,
  }) async {
    try {
      final params = <String, String>{
        'q': query,
        'maxResults': '$maxResults',
        'orderBy': orderBy,
        if (languageRestrict != null && languageRestrict.isNotEmpty)
          'langRestrict': languageRestrict,
        if (apiKey.trim().isNotEmpty) 'key': apiKey.trim(),
      };
      final uri = Uri.https('www.googleapis.com', '/books/v1/volumes', params);
      final resp = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 429) {
        throw const CatalogRateLimitException('Google Books');
      }
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? const [];
      return items
          .map((item) => _parseGoogleVolume(item as Map<String, dynamic>))
          .whereType<OnlineBookResult>()
          .toList();
    } on CatalogRateLimitException {
      rethrow;
    } catch (_) {
      return [];
    }
  }

  OnlineBookResult? _parseGoogleVolume(Map<String, dynamic> item) {
    final info = item['volumeInfo'] as Map<String, dynamic>?;
    if (info == null) return null;
    final title = (info['title'] as String?)?.trim();
    if (title == null || title.isEmpty) return null;

    String? isbn10;
    String? isbn13;
    final identifiers =
        info['industryIdentifiers'] as List<dynamic>? ?? const [];
    for (final rawId in identifiers) {
      final map = rawId as Map<String, dynamic>;
      final type = map['type'] as String?;
      final value = map['identifier'] as String?;
      if (type == 'ISBN_13') isbn13 = value;
      if (type == 'ISBN_10') isbn10 = value;
    }

    final imageLinks = info['imageLinks'] as Map<String, dynamic>?;
    var cover =
        (imageLinks?['thumbnail'] ?? imageLinks?['smallThumbnail']) as String?;
    if (cover != null && cover.startsWith('http://')) {
      cover = cover.replaceFirst('http://', 'https://');
    }

    final publishedDate = info['publishedDate'] as String?;
    final yearMatch = publishedDate != null
        ? RegExp(r'\d{4}').firstMatch(publishedDate)
        : null;
    final year = yearMatch != null ? int.tryParse(yearMatch.group(0)!) : null;

    final rawCategories = info['categories'] as List<dynamic>? ?? const [];
    final genres = rawCategories
        .map((c) => ReadlogCatalogs.normalizeGenreName(c.toString()))
        .where((g) => g.isNotEmpty)
        .toSet()
        .toList();

    return OnlineBookResult(
      externalId: 'gb_${item['id']}',
      source: 'google_books',
      title: title,
      subtitle: info['subtitle'] as String?,
      authors: (info['authors'] as List<dynamic>? ?? const [])
          .map((a) => a.toString())
          .toList(),
      isbn10: isbn10,
      isbn13: isbn13,
      publisher: info['publisher'] as String?,
      publishedDate: publishedDate,
      publishedYear: year,
      pageCount: (info['pageCount'] as num?)?.toInt(),
      languageCode: info['language'] as String?,
      description: info['description'] as String?,
      coverUrl: cover,
      genres: genres,
      averageRating: (info['averageRating'] as num?)?.toDouble(),
    );
  }

  Future<List<OnlineBookResult>> searchOpenLibrary(
    String query, {
    int limit = 20,
  }) async {
    try {
      final uri = Uri.https('openlibrary.org', '/search.json', {
        'q': query,
        'limit': '$limit',
      });
      final resp = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 429) {
        throw const CatalogRateLimitException('Open Library');
      }
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final docs = data['docs'] as List<dynamic>? ?? const [];
      return docs.map((raw) {
        final d = raw as Map<String, dynamic>;
        final coverId = d['cover_i'];
        final isbns = (d['isbn'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        String? isbn13;
        String? isbn10;
        for (final i in isbns) {
          if (i.length == 13 && isbn13 == null) isbn13 = i;
          if (i.length == 10 && isbn10 == null) isbn10 = i;
        }
        final langs = d['language'] as List<dynamic>? ?? const [];
        final subjects = (d['subject'] as List<dynamic>? ?? const [])
            .take(3)
            .map((s) => ReadlogCatalogs.normalizeGenreName(s.toString()))
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
        final year = (d['first_publish_year'] as num?)?.toInt();

        return OnlineBookResult(
          externalId: 'ol_${d['key'] ?? d['title']}',
          source: 'open_library',
          title: (d['title'] as String?) ?? 'Sin título',
          authors: (d['author_name'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
          isbn10: isbn10,
          isbn13: isbn13,
          publishedDate: year?.toString(),
          publishedYear: year,
          pageCount: (d['number_of_pages_median'] as num?)?.toInt(),
          languageCode: langs.isNotEmpty ? langs.first.toString() : null,
          coverUrl: coverId != null
              ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
              : null,
          genres: subjects,
          averageRating: (d['ratings_average'] as num?)?.toDouble(),
        );
      }).toList();
    } on CatalogRateLimitException {
      rethrow;
    } catch (_) {
      return [];
    }
  }

  /// Combina listas abiertas de Open Library y Google Books sin requerir API key.
  Future<RecommendationsResult> fetchRecommendations({
    required String period, // weekly | monthly | yearly
    String googleApiKey = '',
  }) async {
    final shelves = <RecommendationShelf>[];
    final rateLimitedCatalogs = <String>{};

    // 1. Populares de la comunidad (Open Library trending según periodo)
    final olPeriod = switch (period) {
      'weekly' => 'weekly',
      'yearly' => 'yearly',
      _ => 'monthly',
    };
    List<OnlineBookResult> trending = [];
    try {
      trending = await _fetchOpenLibraryTrending(olPeriod);
    } on CatalogRateLimitException catch (error) {
      rateLimitedCatalogs.add(error.catalog);
    }
    if (trending.isNotEmpty) {
      shelves.add(
        RecommendationShelf(
          title: 'Populares en lectores',
          subtitle: switch (period) {
            'weekly' => 'Tendencias de la semana',
            'yearly' => 'Lo más leído del año',
            _ => 'Tendencias del mes',
          },
          books: trending,
        ),
      );
    }

    Future<List<OnlineBookResult>> fetchCategory({
      required String googleQuery,
      required String openLibraryQuery,
    }) async {
      try {
        final googleBooks = await searchGoogleBooks(
          googleQuery,
          apiKey: googleApiKey,
          maxResults: 12,
        );
        if (googleBooks.isNotEmpty) return googleBooks;
      } on CatalogRateLimitException catch (error) {
        rateLimitedCatalogs.add(error.catalog);
      }

      try {
        return await searchOpenLibrary(openLibraryQuery, limit: 12);
      } on CatalogRateLimitException catch (error) {
        rateLimitedCatalogs.add(error.catalog);
        return [];
      }
    }

    final fiction = await fetchCategory(
      googleQuery: 'subject:fiction',
      openLibraryQuery: 'subject:fiction',
    );
    if (fiction.isNotEmpty) {
      shelves.add(
        RecommendationShelf(
          title: 'Ficción recomendada',
          subtitle: fiction.first.source == 'google_books'
              ? 'Selección de Google Books'
              : 'Resultados de Open Library',
          books: fiction,
        ),
      );
    }

    final nonfiction = await fetchCategory(
      googleQuery: 'subject:nonfiction',
      openLibraryQuery: 'subject:nonfiction',
    );
    if (nonfiction.isNotEmpty) {
      shelves.add(
        RecommendationShelf(
          title: 'No ficción recomendada',
          subtitle: nonfiction.first.source == 'google_books'
              ? 'Selección de Google Books'
              : 'Resultados de Open Library',
          books: nonfiction,
        ),
      );
    }

    return RecommendationsResult(
      shelves: shelves,
      warning: rateLimitedCatalogs.isEmpty
          ? null
          : CatalogRateLimitException(rateLimitedCatalogs.join(' y '))
                .userMessage,
    );
  }

  Future<List<OnlineBookResult>> _fetchOpenLibraryTrending(
    String period,
  ) async {
    try {
      final uri = Uri.https('openlibrary.org', '/trending/$period.json', {
        'limit': '16',
      });
      final resp = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 429) {
        throw const CatalogRateLimitException('Open Library');
      }
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final works = data['works'] as List<dynamic>? ?? const [];
      return works.map((raw) {
        final w = raw as Map<String, dynamic>;
        final coverId = w['cover_i'];
        final year = (w['first_publish_year'] as num?)?.toInt();
        return OnlineBookResult(
          externalId: 'ol_trend_${w['key'] ?? w['title']}',
          source: 'open_library',
          title: (w['title'] as String?) ?? 'Sin título',
          authors: (w['author_name'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
          publishedDate: year?.toString(),
          publishedYear: year,
          coverUrl: coverId != null
              ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
              : null,
        );
      }).toList();
    } on CatalogRateLimitException {
      rethrow;
    } catch (_) {
      return [];
    }
  }
}
