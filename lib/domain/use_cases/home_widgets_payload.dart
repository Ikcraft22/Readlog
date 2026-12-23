import '../../l10n/generated/app_localizations.dart';
import '../models/book.dart';
import '../models/goal_and_profile.dart';
import '../models/reading_activity.dart';
import '../models/shelf.dart';
import 'stats_calculator.dart';

/// Datos que consumen los widgets de la pantalla de inicio de Android.
///
/// Los libros privados no se incluyen: la pantalla de inicio la puede ver
/// cualquiera. Lo que depende del día (cita, racha, meta vencida y mes del
/// calendario) se resuelve en Android para que no se quede desactualizado.
Map<String, Object?> buildHomeWidgetsPayload({
  required AppLocalizations l10n,
  required List<Book> books,
  required List<Shelf> shelves,
  required List<ReadingSession> sessions,
  required List<QuoteNote> quotes,
  required List<ReadingGoal> goals,
  required UserProfile profile,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final visible = books.where((book) => !book.isPrivate).toList();
  final visibleById = {for (final book in visible) book.id: book};
  final readingShelfIds = {
    for (final shelf in shelves)
      if (shelf.slug == ShelfSlug.reading) shelf.id,
  };

  DateTime lastActivity(Book book) => book.lastReadAt ?? book.updatedAt;
  final reading =
      visible.where((book) => readingShelfIds.contains(book.shelfId)).toList()
        ..sort((a, b) => lastActivity(b).compareTo(lastActivity(a)));
  final current = reading.isEmpty ? null : reading.first;
  final shelfBooks = reading.isNotEmpty
      ? reading
      : ([...visible]
          ..sort((a, b) => lastActivity(b).compareTo(lastActivity(a))));

  final dayKeysSet = <String>{
    for (final session in sessions) _dayKey(session.startedAt.toLocal()),
    for (final book in books) ...[
      if (book.startedAt != null) _dayKey(book.startedAt!.toLocal()),
      if (book.finishedAt != null) _dayKey(book.finishedAt!.toLocal()),
    ],
  };
  final dayKeys = dayKeysSet.toList()..sort();

  // Portada del libro más reciente leído cada día (solo libros visibles).
  final dayCovers = <String, String>{};
  for (final session in [...sessions]
    ..sort((a, b) => b.startedAt.compareTo(a.startedAt))) {
    final book = visibleById[session.bookId];
    final cover = book?.localCoverPath;
    if (cover != null && cover.isNotEmpty) {
      dayCovers.putIfAbsent(_dayKey(session.startedAt.toLocal()), () => cover);
    }
  }
  for (final book in visible) {
    final cover = book.localCoverPath;
    if (cover == null || cover.isEmpty) continue;
    if (book.finishedAt != null) {
      dayCovers.putIfAbsent(_dayKey(book.finishedAt!.toLocal()), () => cover);
    }
    if (book.startedAt != null) {
      dayCovers.putIfAbsent(_dayKey(book.startedAt!.toLocal()), () => cover);
    }
  }

  final weekdayLabels = l10n.widgetWeekdays.split(' ');
  final weekDays = [
    for (var i = 6; i >= 0; i--)
      () {
        final d = DateTime(today.year, today.month, today.day - i);
        final key = _dayKey(d);
        final label = weekdayLabels.length == 7
            ? weekdayLabels[d.weekday - 1]
            : '';
        return {'label': label, 'read': dayKeysSet.contains(key)};
      }(),
  ];

  // Resumen anual para cuando no hay meta activa (estilo Reading Goals).
  final yearStart = DateTime(today.year, 1, 1);
  final yearEnd = DateTime(today.year, 12, 31, 23, 59, 59);
  final yearBooks = books
      .where(
        (b) =>
            b.finishedAt != null &&
            !b.finishedAt!.isBefore(yearStart) &&
            !b.finishedAt!.isAfter(yearEnd),
      )
      .length;
  final yearSessions = sessions.where(
    (s) => !s.startedAt.isBefore(yearStart) && !s.startedAt.isAfter(yearEnd),
  );
  final yearPages = yearSessions.fold<int>(0, (sum, s) => sum + s.pagesRead);
  final yearMinutes = yearSessions.fold<int>(
    0,
    (sum, s) => sum + s.durationMinutes,
  );

  final streak = StatsCalculator.compute(
    allBooks: books,
    shelves: shelves,
    sessions: sessions,
    quotes: quotes,
    now: today,
  ).currentStreakDays;

  final ownQuote = profile.quoteOfTheDay?.trim() ?? '';
  final quoteList = ownQuote.isNotEmpty
      ? [
          {'text': ownQuote, 'source': ''},
        ]
      : [
          for (final quote
              in quotes
                  .where(
                    (q) =>
                        q.kind == QuoteNoteKind.quote &&
                        visibleById.containsKey(q.bookId),
                  )
                  .take(30))
            {
              'text': quote.content,
              'source': visibleById[quote.bookId]!.title,
              'route': '/book/${quote.bookId}',
            },
        ];

  final activeGoals =
      goals
          .where(
            (g) => !today.isBefore(g.startDate) && !today.isAfter(g.endDate),
          )
          .toList()
        ..sort(
          (a, b) =>
              (b.isPinnedToProfile ? 1 : 0) - (a.isPinnedToProfile ? 1 : 0),
        );
  Map<String, Object?>? goalData;
  if (activeGoals.isNotEmpty) {
    final goal = activeGoals.first;
    final done = StatsCalculator.computeGoalProgress(
      goal: goal,
      books: books,
      shelves: shelves,
      sessions: sessions,
    );
    final title = goal.title?.trim() ?? '';
    goalData = {
      'title': title.isEmpty ? l10n.widgetGoalName : title,
      'value': switch (goal.metric) {
        GoalMetric.books => l10n.widgetGoalBooks(done, goal.targetAmount),
        GoalMetric.pages => l10n.widgetGoalPages(done, goal.targetAmount),
        GoalMetric.minutes => l10n.widgetGoalMinutes(done, goal.targetAmount),
      },
      'done': done,
      'target': goal.targetAmount,
      'percent': goal.targetAmount <= 0
          ? 0
          : (done * 100 ~/ goal.targetAmount).clamp(0, 100),
      'endDay': _dayKey(goal.endDate),
    };
  }

  // Libros que se pueden elegir en el widget de temporizador.
  final pickerBooks = [...visible]
    ..sort((a, b) => lastActivity(b).compareTo(lastActivity(a)));

  return {
    'shelf': {
      'title': reading.isNotEmpty ? l10n.widgetReading : l10n.widgetShelfRecent,
      'empty': l10n.widgetNoBooks,
      'books': [
        for (final book in shelfBooks.take(4))
          {
            'title': book.title,
            'cover': book.localCoverPath,
            'route': '/book/${book.id}',
          },
      ],
    },
    'quote': {
      'title': l10n.quoteOfTheDayTitle,
      'empty': l10n.widgetNoQuotes,
      'items': quoteList,
    },
    'timer': {
      'title': l10n.widgetTimerName,
      'book': current?.title ?? l10n.widgetNoCurrentBook,
      'action': current == null ? l10n.widgetOpenLibrary : l10n.start,
      'route': current == null ? '/library' : '/book/${current.id}?timer=1',
      'books': [
        for (final book in pickerBooks.take(100))
          {
            'id': book.id,
            'title': book.title,
            'author': book.authors.join(', '),
            'cover': book.localCoverPath,
          },
      ],
    },
    'progress': {
      'title': current?.title ?? l10n.widgetNoCurrentBook,
      'author': current?.primaryAuthor ?? '',
      'cover': current?.localCoverPath,
      'value': current == null || (current.pageCount ?? 0) <= 0
          ? ''
          : l10n.widgetProgressValue(
              current.progressPercent,
              current.currentPage,
              current.pageCount!,
            ),
      'percent': current?.progressPercent ?? 0,
      'route': current == null ? '/library' : '/book/${current.id}',
    },
    'goal': {
      'title': l10n.widgetGoalName,
      'empty': l10n.widgetNoGoal,
      'current': goalData,
      'summary': {
        'books': yearBooks,
        'pages': yearPages,
        'minutes': yearMinutes,
      },
    },
    'streak': {
      'title': l10n.widgetStreakName,
      'value': l10n.widgetStreakDays(streak),
      'zero': l10n.widgetStreakDays(0),
      'lastDay': dayKeys.isEmpty ? null : dayKeys.last,
      'weekDays': weekDays,
    },
    'calendar': {
      'title': l10n.widgetCalendarName,
      'weekdays': weekdayLabels,
      'months': l10n.widgetMonths.split(' '),
      'days': dayKeys,
      'dayCovers': dayCovers,
    },
  };
}

String _dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
