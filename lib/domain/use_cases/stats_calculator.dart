import '../../core/constants/catalogs.dart';
import '../models/book.dart';
import '../models/goal_and_profile.dart';
import '../models/reading_activity.dart';
import '../models/shelf.dart';

class StatsFilter {
  const StatsFilter({
    this.year,
    this.includeWishlist = false,
    this.shelfIds = const {},
    this.genres = const {},
    this.formats = const {},
    this.authors = const {},
    this.tags = const {},
  });

  final int? year;
  final bool includeWishlist;
  final Set<String> shelfIds;
  final Set<String> genres;
  final Set<String> formats;
  final Set<String> authors;
  final Set<String> tags;

  bool get hasCustomFilters =>
      includeWishlist ||
      shelfIds.isNotEmpty ||
      genres.isNotEmpty ||
      formats.isNotEmpty ||
      authors.isNotEmpty ||
      tags.isNotEmpty;
}

class MilestoneProgress {
  const MilestoneProgress({
    required this.id,
    required this.title,
    required this.description,
    required this.currentValue,
    required this.thresholds,
    required this.unit,
  });

  final String id;
  final String title;
  final String description;
  final int currentValue;
  final List<int> thresholds;
  final String unit;

  int get currentLevel => thresholds.where((t) => currentValue >= t).length;
  int get maxLevel => thresholds.length;

  int? get nextThreshold {
    for (final t in thresholds) {
      if (currentValue < t) return t;
    }
    return null;
  }

  double get progressToNext {
    final next = nextThreshold;
    if (next == null) return 1.0;
    final prev = currentLevel == 0 ? 0 : thresholds[currentLevel - 1];
    final span = next - prev;
    if (span <= 0) return 1.0;
    return ((currentValue - prev) / span).clamp(0.0, 1.0);
  }
}

class ReadlogStatsSnapshot {
  const ReadlogStatsSnapshot({
    required this.totalBooksInLibrary,
    required this.totalBooksFiltered,
    required this.finishedBooksCount,
    required this.abandonedBooksCount,
    required this.startedBooksCount,
    required this.totalPagesRead,
    required this.totalChaptersRead,
    required this.totalMinutesRead,
    required this.totalMinutesListened,
    required this.totalSessions,
    required this.daysReadCount,
    required this.bestStreakDays,
    required this.currentStreakDays,
    required this.averagePagesPerDay,
    required this.averageDaysToFinish,
    required this.fastestFinishDays,
    required this.mostPagesInADay,
    required this.averageBookLength,
    required this.longestBook,
    required this.shortestBook,
    required this.averageRating,
    required this.abandonmentRatePercent,
    required this.monthlyPages,
    required this.previousYearMonthlyPages,
    required this.genreCounts,
    required this.authorCounts,
    required this.formatCounts,
    required this.languageCounts,
    required this.pageBucketCounts,
    required this.ratingBucketCounts,
    required this.milestones,
    required this.estimatedPagesPerHour,
  });

  final int totalBooksInLibrary;
  final int totalBooksFiltered;
  final int finishedBooksCount;
  final int abandonedBooksCount;
  final int startedBooksCount;
  final int totalPagesRead;
  final int totalChaptersRead;
  final int totalMinutesRead;
  final int totalMinutesListened;
  final int totalSessions;
  final int daysReadCount;
  final int bestStreakDays;
  final int currentStreakDays;
  final double averagePagesPerDay;
  final double averageDaysToFinish;
  final int? fastestFinishDays;
  final int mostPagesInADay;
  final double averageBookLength;
  final Book? longestBook;
  final Book? shortestBook;
  final double? averageRating;
  final double abandonmentRatePercent;
  final List<int> monthlyPages; // 12 entries (Jan..Dec)
  final List<int> previousYearMonthlyPages;
  final Map<String, int> genreCounts;
  final Map<String, int> authorCounts;
  final Map<String, int> formatCounts;
  final Map<String, int> languageCounts;
  final Map<String, int> pageBucketCounts;
  final Map<String, int> ratingBucketCounts;
  final List<MilestoneProgress> milestones;
  final double estimatedPagesPerHour;
}

class StatsCalculator {
  const StatsCalculator._();

  static ReadlogStatsSnapshot compute({
    required List<Book> allBooks,
    required List<Shelf> shelves,
    required List<ReadingSession> sessions,
    required List<QuoteNote> quotes,
    StatsFilter filter = const StatsFilter(),
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final targetYear = filter.year ?? currentNow.year;

    final shelfSlugById = <String, ShelfSlug>{
      for (final s in shelves) s.id: s.slug,
    };

    // Filtrar libros de manera consistente: por defecto se excluye Lista de Deseos
    final eligibleBooks = allBooks.where((book) {
      final slug = shelfSlugById[book.shelfId] ?? ShelfSlug.custom;
      if (!filter.includeWishlist &&
          slug == ShelfSlug.wishlist &&
          !filter.shelfIds.contains(book.shelfId)) {
        return false;
      }
      if (filter.shelfIds.isNotEmpty &&
          !filter.shelfIds.contains(book.shelfId)) {
        return false;
      }
      if (filter.formats.isNotEmpty &&
          !filter.formats.contains(book.format.code)) {
        return false;
      }
      if (filter.genres.isNotEmpty &&
          !book.genres.any((g) => filter.genres.contains(g))) {
        return false;
      }
      if (filter.authors.isNotEmpty &&
          !book.authors.any((a) => filter.authors.contains(a))) {
        return false;
      }
      if (filter.tags.isNotEmpty &&
          !book.tags.any((t) => filter.tags.contains(t))) {
        return false;
      }
      return true;
    }).toList();

    final eligibleIds = eligibleBooks.map((b) => b.id).toSet();
    final eligibleSessions = sessions
        .where((s) => eligibleIds.contains(s.bookId))
        .toList();

    final finishedBooks = eligibleBooks.where((b) {
      final slug = shelfSlugById[b.shelfId];
      return slug == ShelfSlug.finished || b.finishedAt != null;
    }).toList();

    final abandonedBooks = eligibleBooks.where((b) {
      return shelfSlugById[b.shelfId] == ShelfSlug.abandoned;
    }).toList();

    final startedBooks = eligibleBooks.where((b) {
      final slug = shelfSlugById[b.shelfId];
      return slug == ShelfSlug.reading ||
          slug == ShelfSlug.finished ||
          slug == ShelfSlug.abandoned ||
          b.currentPage > 0 ||
          b.startedAt != null;
    }).toList();

    // Páginas leídas: suma de sesiones si existen, o currentPage/pageCount de libros sin sesiones
    final sessionBookIds = eligibleSessions.map((s) => s.bookId).toSet();
    var totalPages = 0;
    var totalChaptersRead = 0;
    var totalMinutesRead = 0;
    var totalMinutesListened = 0;

    final pagesByDay = <DateTime, int>{};
    final activeDays = <DateTime>{};
    final monthlyPages = List<int>.filled(12, 0);
    final prevYearMonthlyPages = List<int>.filled(12, 0);

    for (final s in eligibleSessions) {
      totalPages += s.pagesRead;
      totalChaptersRead += s.chaptersRead.clamp(0, 99999).toInt();
      if (s.isListening) {
        totalMinutesListened += s.durationMinutes;
      } else {
        totalMinutesRead += s.durationMinutes;
      }
      final day = DateTime(
        s.startedAt.year,
        s.startedAt.month,
        s.startedAt.day,
      );
      activeDays.add(day);
      pagesByDay[day] = (pagesByDay[day] ?? 0) + s.pagesRead;

      if (s.startedAt.year == targetYear) {
        monthlyPages[s.startedAt.month - 1] += s.pagesRead;
      } else if (s.startedAt.year == targetYear - 1) {
        prevYearMonthlyPages[s.startedAt.month - 1] += s.pagesRead;
      }
    }

    for (final b in eligibleBooks) {
      if (!sessionBookIds.contains(b.id)) {
        final slug = shelfSlugById[b.shelfId];
        final pages = slug == ShelfSlug.finished
            ? (b.pageCount ?? b.currentPage)
            : b.currentPage;
        if (pages > 0) {
          totalPages += pages;
          final refDate =
              b.finishedAt ?? b.lastReadAt ?? b.startedAt ?? b.updatedAt;
          final day = DateTime(refDate.year, refDate.month, refDate.day);
          activeDays.add(day);
          pagesByDay[day] = (pagesByDay[day] ?? 0) + pages;
          if (refDate.year == targetYear) {
            monthlyPages[refDate.month - 1] += pages;
          } else if (refDate.year == targetYear - 1) {
            prevYearMonthlyPages[refDate.month - 1] += pages;
          }
        }
      }
      if (b.startedAt != null) {
        activeDays.add(
          DateTime(b.startedAt!.year, b.startedAt!.month, b.startedAt!.day),
        );
      }
      if (b.finishedAt != null) {
        activeDays.add(
          DateTime(b.finishedAt!.year, b.finishedAt!.month, b.finishedAt!.day),
        );
      }
    }

    // Rachas (mejor y actual)
    final sortedDays = activeDays.toList()..sort();
    var bestStreak = 0;
    var streak = 0;
    DateTime? prevDay;
    for (final day in sortedDays) {
      if (prevDay != null && day.difference(prevDay).inDays == 1) {
        streak++;
      } else {
        streak = 1;
      }
      if (streak > bestStreak) bestStreak = streak;
      prevDay = day;
    }

    var currentStreak = 0;
    final today = DateTime(currentNow.year, currentNow.month, currentNow.day);
    var cursor = activeDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (activeDays.contains(cursor)) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final mostPagesInADay = pagesByDay.values.isEmpty
        ? 0
        : pagesByDay.values.reduce((a, b) => a > b ? a : b);

    final daysCount = activeDays.length;
    final avgPagesPerDay = daysCount == 0 ? 0.0 : totalPages / daysCount;

    // Duración para terminar
    final finishDurations = <int>[];
    for (final b in finishedBooks) {
      if (b.startedAt != null && b.finishedAt != null) {
        final days = b.finishedAt!.difference(b.startedAt!).inDays + 1;
        if (days > 0) finishDurations.add(days);
      }
    }
    final avgDaysToFinish = finishDurations.isEmpty
        ? 0.0
        : finishDurations.reduce((a, b) => a + b) / finishDurations.length;
    final fastestFinish = finishDurations.isEmpty
        ? null
        : finishDurations.reduce((a, b) => a < b ? a : b);

    // Longitud de libros
    final booksWithPages = eligibleBooks
        .where((b) => (b.pageCount ?? 0) > 0)
        .toList();
    final avgLength = booksWithPages.isEmpty
        ? 0.0
        : booksWithPages.map((b) => b.pageCount!).reduce((a, b) => a + b) /
              booksWithPages.length;
    Book? longestBook;
    Book? shortestBook;
    for (final b in booksWithPages) {
      if (longestBook == null || b.pageCount! > longestBook.pageCount!) {
        longestBook = b;
      }
      if (shortestBook == null || b.pageCount! < shortestBook.pageCount!) {
        shortestBook = b;
      }
    }

    // Calificación promedio
    final ratedBooks = eligibleBooks.where((b) => (b.rating ?? 0) > 0).toList();
    final avgRating = ratedBooks.isEmpty
        ? null
        : ratedBooks.map((b) => b.rating!).reduce((a, b) => a + b) /
              ratedBooks.length;

    // Tasa de abandono
    final abandonmentRate = startedBooks.isEmpty
        ? 0.0
        : (abandonedBooks.length / startedBooks.length) * 100.0;

    // Distribuciones
    final genreCounts = <String, int>{};
    final authorCounts = <String, int>{};
    final formatCounts = <String, int>{};
    final languageCounts = <String, int>{};
    final pageBuckets = <String, int>{
      '< 200 pág.': 0,
      '200–399 pág.': 0,
      '400–599 pág.': 0,
      '600+ pág.': 0,
    };
    final ratingBuckets = <String, int>{};

    for (final b in eligibleBooks) {
      for (final g in b.genres) {
        final norm = ReadlogCatalogs.normalizeGenreName(g);
        if (norm.isNotEmpty) {
          genreCounts[norm] = (genreCounts[norm] ?? 0) + 1;
        }
      }
      for (final a in b.authors) {
        if (a.trim().isNotEmpty) {
          authorCounts[a.trim()] = (authorCounts[a.trim()] ?? 0) + 1;
        }
      }
      formatCounts[b.format.label] = (formatCounts[b.format.label] ?? 0) + 1;
      final langLabel = ReadlogCatalogs.languageLabel(b.languageCode);
      languageCounts[langLabel] = (languageCounts[langLabel] ?? 0) + 1;

      final p = b.pageCount;
      if (p != null && p > 0) {
        if (p < 200) {
          pageBuckets['< 200 pág.'] = pageBuckets['< 200 pág.']! + 1;
        } else if (p < 400) {
          pageBuckets['200–399 pág.'] = pageBuckets['200–399 pág.']! + 1;
        } else if (p < 600) {
          pageBuckets['400–599 pág.'] = pageBuckets['400–599 pág.']! + 1;
        } else {
          pageBuckets['600+ pág.'] = pageBuckets['600+ pág.']! + 1;
        }
      }
      if (b.rating != null && b.rating! > 0) {
        final starKey =
            '${b.rating!.toStringAsFixed(b.rating! % 1 == 0 ? 0 : 1)} ★';
        ratingBuckets[starKey] = (ratingBuckets[starKey] ?? 0) + 1;
      }
    }

    // Hitos permanentes
    final epicBooksCount = finishedBooks
        .where((b) => (b.pageCount ?? 0) >= 500)
        .length;
    final reviewsCount = eligibleBooks
        .where((b) => (b.rating ?? 0) > 0 && (b.description ?? '').isNotEmpty)
        .length;
    final readingHours = (totalMinutesRead / 60).floor();
    final listeningHours = (totalMinutesListened / 60).floor();
    final milestones = <MilestoneProgress>[
      MilestoneProgress(
        id: 'books_read',
        title: 'Libros leídos',
        description: 'Completa libros de tu biblioteca para subir de nivel.',
        currentValue: finishedBooks.length,
        thresholds: const [1, 5, 10, 25, 50, 100, 250],
        unit: 'libros',
      ),
      MilestoneProgress(
        id: 'pages_read',
        title: 'Páginas leídas',
        description: 'Acumula páginas en sesiones y lecturas completadas.',
        currentValue: totalPages,
        thresholds: const [500, 1000, 5000, 10000, 25000, 50000],
        unit: 'páginas',
      ),
      MilestoneProgress(
        id: 'sessions',
        title: 'Sesiones de lectura',
        description: 'Registra sesiones cronometradas o manuales.',
        currentValue: eligibleSessions.length,
        thresholds: const [1, 10, 25, 50, 100, 250],
        unit: 'sesiones',
      ),
      MilestoneProgress(
        id: 'reading_hours',
        title: 'Horas de lectura',
        description: 'Tiempo total dedicado a leer.',
        currentValue: readingHours,
        thresholds: const [1, 10, 25, 50, 100, 250],
        unit: 'horas',
      ),
      MilestoneProgress(
        id: 'listening_hours',
        title: 'Horas de escucha',
        description: 'Tiempo total escuchando audiolibros.',
        currentValue: listeningHours,
        thresholds: const [1, 10, 25, 50, 100],
        unit: 'horas',
      ),
      MilestoneProgress(
        id: 'quotes',
        title: 'Citas guardadas',
        description: 'Conserva frases y fragmentos memorables.',
        currentValue: quotes.length,
        thresholds: const [1, 10, 25, 50, 100],
        unit: 'citas',
      ),
      MilestoneProgress(
        id: 'reviews',
        title: 'Reseñas y valoraciones',
        description: 'Califica y reseña los libros que terminas.',
        currentValue: reviewsCount,
        thresholds: const [1, 5, 15, 30, 50],
        unit: 'reseñas',
      ),
      MilestoneProgress(
        id: 'streak',
        title: 'Racha de lectura',
        description: 'Días consecutivos con actividad de lectura.',
        currentValue: bestStreak,
        thresholds: const [3, 7, 14, 30, 60, 100],
        unit: 'días',
      ),
      MilestoneProgress(
        id: 'epic_books',
        title: 'Libros épicos',
        description: 'Termina libros de 500 páginas o más.',
        currentValue: epicBooksCount,
        thresholds: const [1, 3, 5, 10, 20],
        unit: 'libros',
      ),
    ];

    final estimatedSpeed = totalMinutesRead > 0
        ? (totalPages / (totalMinutesRead / 60.0))
        : 0.0;

    return ReadlogStatsSnapshot(
      totalBooksInLibrary: allBooks.length,
      totalBooksFiltered: eligibleBooks.length,
      finishedBooksCount: finishedBooks.length,
      abandonedBooksCount: abandonedBooks.length,
      startedBooksCount: startedBooks.length,
      totalPagesRead: totalPages,
      totalChaptersRead: totalChaptersRead,
      totalMinutesRead: totalMinutesRead,
      totalMinutesListened: totalMinutesListened,
      totalSessions: eligibleSessions.length,
      daysReadCount: daysCount,
      bestStreakDays: bestStreak,
      currentStreakDays: currentStreak,
      averagePagesPerDay: avgPagesPerDay,
      averageDaysToFinish: avgDaysToFinish,
      fastestFinishDays: fastestFinish,
      mostPagesInADay: mostPagesInADay,
      averageBookLength: avgLength,
      longestBook: longestBook,
      shortestBook: shortestBook,
      averageRating: avgRating,
      abandonmentRatePercent: abandonmentRate,
      monthlyPages: monthlyPages,
      previousYearMonthlyPages: prevYearMonthlyPages,
      genreCounts: genreCounts,
      authorCounts: authorCounts,
      formatCounts: formatCounts,
      languageCounts: languageCounts,
      pageBucketCounts: pageBuckets,
      ratingBucketCounts: ratingBuckets,
      milestones: milestones,
      estimatedPagesPerHour: estimatedSpeed,
    );
  }

  /// Calcula el progreso actual de una meta de lectura.
  static int computeGoalProgress({
    required ReadingGoal goal,
    required List<Book> books,
    required List<Shelf> shelves,
    required List<ReadingSession> sessions,
  }) {
    final shelfSlugById = {for (final s in shelves) s.id: s.slug};
    final hasBookFilter = goal.selectedBookIds.isNotEmpty;
    final allowedBookIds = goal.selectedBookIds.toSet();

    bool inRange(DateTime? dt) {
      if (dt == null) return false;
      return !dt.isBefore(goal.startDate) && !dt.isAfter(goal.endDate);
    }

    switch (goal.metric) {
      case GoalMetric.books:
        return books.where((b) {
          if (hasBookFilter && !allowedBookIds.contains(b.id)) return false;
          if (shelfSlugById[b.shelfId] != ShelfSlug.finished) return false;
          if (goal.activityFilter == GoalActivityFilter.listeningOnly &&
              b.format != BookFormat.audiobook) {
            return false;
          }
          if (goal.activityFilter == GoalActivityFilter.readingOnly &&
              b.format == BookFormat.audiobook) {
            return false;
          }
          return inRange(b.finishedAt ?? b.updatedAt);
        }).length;

      case GoalMetric.pages:
        final matchingSessions = sessions.where((s) {
          if (hasBookFilter && !allowedBookIds.contains(s.bookId)) return false;
          if (goal.activityFilter == GoalActivityFilter.readingOnly &&
              s.isListening) {
            return false;
          }
          if (goal.activityFilter == GoalActivityFilter.listeningOnly &&
              !s.isListening) {
            return false;
          }
          return inRange(s.startedAt);
        });
        return matchingSessions.fold<int>(0, (sum, s) => sum + s.pagesRead);

      case GoalMetric.minutes:
        final matchingSessions = sessions.where((s) {
          if (hasBookFilter && !allowedBookIds.contains(s.bookId)) return false;
          if (goal.activityFilter == GoalActivityFilter.readingOnly &&
              s.isListening) {
            return false;
          }
          if (goal.activityFilter == GoalActivityFilter.listeningOnly &&
              !s.isListening) {
            return false;
          }
          return inRange(s.startedAt);
        });
        return matchingSessions.fold<int>(
          0,
          (sum, s) => sum + s.durationMinutes,
        );
    }
  }
}
