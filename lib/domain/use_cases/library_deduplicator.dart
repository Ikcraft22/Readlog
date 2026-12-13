import '../../core/constants/catalogs.dart';
import '../models/book.dart';

class MergeSuggestion {
  const MergeSuggestion({
    required this.kind, // author | genre | title
    required this.canonicalValue,
    required this.variants,
    required this.affectedBookIds,
  });

  final String kind;
  final String canonicalValue;
  final List<String> variants;
  final List<String> affectedBookIds;
}

class LibraryDeduplicator {
  const LibraryDeduplicator._();

  static String _fold(String input) {
    var s = input.trim().toLowerCase();
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    replacements.forEach((k, v) => s = s.replaceAll(k, v));
    return s
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static int _accentCount(String input) =>
      RegExp(r'[^\x00-\x7F]').allMatches(input).length;

  static List<MergeSuggestion> analyze(List<Book> books) {
    final suggestions = <MergeSuggestion>[];

    // 1. Autores equivalentes (ej. "Gabriel Garcia Marquez" vs "Gabriel García Márquez")
    final authorGroups = <String, Map<String, Set<String>>>{};
    for (final book in books) {
      for (final a in book.authors) {
        final key = _fold(a);
        if (key.isEmpty) continue;
        authorGroups.putIfAbsent(key, () => {});
        authorGroups[key]!.putIfAbsent(a, () => {}).add(book.id);
      }
    }
    for (final entry in authorGroups.entries) {
      if (entry.value.length > 1) {
        // Gana la variante más larga; a igualdad, la que conserva más tildes
        // y, por último, el orden alfabético para que el resultado sea estable.
        final variants = entry.value.keys.toList()
          ..sort((a, b) {
            final byLength = b.length.compareTo(a.length);
            if (byLength != 0) return byLength;
            final byAccents = _accentCount(b).compareTo(_accentCount(a));
            if (byAccents != 0) return byAccents;
            return a.compareTo(b);
          });
        final affected = entry.value.values.expand((e) => e).toSet().toList();
        suggestions.add(
          MergeSuggestion(
            kind: 'author',
            canonicalValue: variants.first,
            variants: variants,
            affectedBookIds: affected,
          ),
        );
      }
    }

    // 2. Géneros duplicados o sin normalizar (ej. "Classics" vs "Clasico" vs "Clásicos")
    final genreGroups = <String, Map<String, Set<String>>>{};
    for (final book in books) {
      for (final g in book.genres) {
        final canonical = ReadlogCatalogs.normalizeGenreName(g);
        if (canonical.isEmpty) continue;
        genreGroups.putIfAbsent(canonical, () => {});
        genreGroups[canonical]!.putIfAbsent(g, () => {}).add(book.id);
      }
    }
    for (final entry in genreGroups.entries) {
      final hasNonCanonical = entry.value.keys.any((raw) => raw != entry.key);
      if (entry.value.length > 1 || hasNonCanonical) {
        final affected = entry.value.values.expand((e) => e).toSet().toList();
        suggestions.add(
          MergeSuggestion(
            kind: 'genre',
            canonicalValue: entry.key,
            variants: entry.value.keys.toList(),
            affectedBookIds: affected,
          ),
        );
      }
    }

    return suggestions;
  }

  /// Aplica una lista de sugerencias y devuelve los libros actualizados de forma inmutable.
  static List<Book> applySuggestions(
    List<Book> books,
    List<MergeSuggestion> suggestions,
  ) {
    final now = DateTime.now().toUtc();
    final authorMap = <String, String>{};
    final genreMap = <String, String>{};

    for (final s in suggestions) {
      if (s.kind == 'author') {
        for (final v in s.variants) {
          authorMap[v] = s.canonicalValue;
        }
      } else if (s.kind == 'genre') {
        for (final v in s.variants) {
          genreMap[v] = s.canonicalValue;
        }
      }
    }

    return books.map((b) {
      var changed = false;
      final newAuthors = b.authors
          .map((a) {
            final mapped = authorMap[a];
            if (mapped != null && mapped != a) {
              changed = true;
              return mapped;
            }
            return a;
          })
          .toSet()
          .toList();

      final newGenres = b.genres
          .map((g) {
            final mapped = genreMap[g];
            if (mapped != null && mapped != g) {
              changed = true;
              return mapped;
            }
            return g;
          })
          .toSet()
          .toList();

      if (!changed) return b;
      return b.copyWith(authors: newAuthors, genres: newGenres, updatedAt: now);
    }).toList();
  }
}
