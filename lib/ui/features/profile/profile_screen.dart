import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
import '../../../domain/use_cases/stats_calculator.dart';
import '../../core/widgets/book_cover_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final repo = widget.repository;
        final profile = repo.profile;
        final stats = StatsCalculator.compute(
          allBooks: repo.books,
          shelves: repo.shelves,
          sessions: repo.sessions,
          quotes: repo.quotes,
        );
        final pinnedGoals = repo.goals
            .where((g) => g.isPinnedToProfile)
            .toList();
        final primaryGoal = pinnedGoals.isNotEmpty
            ? pinnedGoals.first
            : (repo.goals.isNotEmpty ? repo.goals.first : null);

        final visibleCardIds = profile.profileCardsOrder
            .where((c) => !profile.hiddenProfileCards.contains(c))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.profile),
            actions: [
              IconButton(
                tooltip: context.l10n.shareProfile,
                icon: const Icon(Icons.share_rounded),
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(
                      text: context.l10n.profileShareMessage(
                        profile.displayName,
                        profile.username,
                        stats.finishedBooksCount,
                        stats.totalPagesRead,
                        stats.daysReadCount,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: context.l10n.settings,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Encabezado del perfil
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage:
                            (!kIsWeb &&
                                profile.avatarPath != null &&
                                File(profile.avatarPath!).existsSync())
                            ? FileImage(File(profile.avatarPath!))
                            : null,
                        child: (profile.avatarPath == null || kIsWeb)
                            ? Text(
                                profile.displayName.isEmpty
                                    ? 'R'
                                    : profile.displayName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              profile.username,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                            ),
                            if (profile.bio.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                profile.bio,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final cardId in visibleCardIds)
                _buildProfileCard(
                  context,
                  cardId: cardId,
                  repo: repo,
                  stats: stats,
                  primaryGoal: primaryGoal,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required String cardId,
    required ReadlogRepository repo,
    required ReadlogStatsSnapshot stats,
    required ReadingGoal? primaryGoal,
  }) {
    switch (cardId) {
      case 'quick_stats':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.summaryStatistics,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => context.go('/stats'),
                      child: Text(context.l10n.view),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniStat(
                      '${stats.totalBooksFiltered}',
                      context.l10n.booksReading,
                    ),
                    _MiniStat('${stats.daysReadCount}', context.l10n.daysRead),
                    _MiniStat(
                      '${stats.totalPagesRead}',
                      context.l10n.pagesRead,
                    ),
                  ],
                ),
                if (stats.totalBooksInLibrary != stats.totalBooksFiltered)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.l10n.libraryTotalWishlist(
                        stats.totalBooksInLibrary,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        );

      case 'goal':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: primaryGoal == null
                ? ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(context.l10n.createReadingGoal),
                    subtitle: Text(context.l10n.goalEmptyDescription),
                    trailing: FilledButton(
                      onPressed: () => context.push('/profile/goals'),
                      child: Text(context.l10n.createGoal),
                    ),
                  )
                : _GoalRingSummary(
                    goal: primaryGoal,
                    repo: repo,
                    onManageGoals: () => context.push('/profile/goals'),
                  ),
          ),
        );

      case 'calendar':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: _MonthlyReadingCalendar(
              month: _calendarMonth,
              repo: repo,
              onChangeMonth: (delta) => setState(() {
                _calendarMonth = DateTime(
                  _calendarMonth.year,
                  _calendarMonth.month + delta,
                );
              }),
            ),
          ),
        );

      case 'shelves':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.shelves,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final s in repo.shelves)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      ReadlogCatalogs.shelfIcons[s.iconKey] ??
                          Icons.auto_stories,
                      color: Color(s.colorHex),
                    ),
                    title: Text(s.name),
                    trailing: Text('${repo.booksForShelf(s.id).length}'),
                    onTap: () => context.push('/library/shelf/${s.id}'),
                  ),
              ],
            ),
          ),
        );

      case 'reading_now':
        final readingShelf = repo.shelfBySlug(ShelfSlug.reading);
        final readingBooks = readingShelf == null
            ? const <Book>[]
            : repo.booksForShelf(readingShelf.id);
        if (readingBooks.isEmpty) return const SizedBox.shrink();
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.readingNow,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in readingBooks.take(3))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BookCoverThumbnail(book: b, width: 38, height: 56),
                    title: Text(b.title),
                    subtitle: Text(
                      context.l10n.completedPercent(b.progressPercent),
                    ),
                    onTap: () => context.push('/book/${b.id}'),
                  ),
              ],
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _GoalRingSummary extends StatelessWidget {
  const _GoalRingSummary({
    required this.goal,
    required this.repo,
    required this.onManageGoals,
  });

  final ReadingGoal goal;
  final ReadlogRepository repo;
  final VoidCallback onManageGoals;

  @override
  Widget build(BuildContext context) {
    final current = StatsCalculator.computeGoalProgress(
      goal: goal,
      books: repo.books,
      shelves: repo.shelves,
      sessions: repo.sessions,
    );
    final fraction = goal.targetAmount <= 0
        ? 0.0
        : (current / goal.targetAmount).clamp(0.0, 1.0);
    final ringColor = Color(goal.ringColorHex);
    final now = DateTime.now();
    final daysUntilStart = goal.startDate.difference(now).inDays;

    return InkWell(
      onTap: onManageGoals,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 8,
                  color: ringColor,
                  backgroundColor: ringColor.withValues(alpha: 0.18),
                ),
                Center(
                  child: Text(
                    '${(fraction * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title?.isNotEmpty == true
                      ? goal.title!
                      : context.l10n.goalYear(goal.startDate.year),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.goalCurrentProgress(
                    current,
                    goal.targetAmount,
                    goal.metric.label.toLowerCase(),
                  ),
                ),
                if (daysUntilStart > 0)
                  Text(
                    context.l10n.goalStartsInDays(daysUntilStart),
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  Text(
                    context.l10n.goalUntilDate(
                      DateFormat('dd/MM/yyyy').format(goal.endDate),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _MonthlyReadingCalendar extends StatelessWidget {
  const _MonthlyReadingCalendar({
    required this.month,
    required this.repo,
    required this.onChangeMonth,
  });

  final DateTime month;
  final ReadlogRepository repo;
  final ValueChanged<int> onChangeMonth;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final startWeekday =
        repo.settings.calendarFirstDayOfWeek; // 1 = lun, 7 = dom
    final leadingBlanks = (firstDay.weekday - startWeekday + 7) % 7;

    final booksById = {for (final b in repo.books) b.id: b};
    final dayBooks = <int, Book>{};

    for (final s in repo.sessions) {
      final local = s.startedAt.toLocal();
      if (local.year == month.year && local.month == month.month) {
        final b = booksById[s.bookId];
        if (b != null) dayBooks[local.day] = b;
      }
    }
    for (final b in repo.books) {
      if (b.finishedAt != null) {
        final local = b.finishedAt!.toLocal();
        if (local.year == month.year && local.month == month.month) {
          dayBooks.putIfAbsent(local.day, () => b);
        }
      }
    }

    final weekdayHeaders = List.generate(7, (index) {
      final weekday = ((startWeekday - 1 + index) % 7) + 1;
      return DateFormat.E('es')
          .format(DateTime(2024, 1, weekday))
          .substring(0, 1)
          .toUpperCase();
    });

    final monthLabel = DateFormat.yMMMM('es').format(month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.readingCalendar,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => onChangeMonth(-1),
                ),
                Text(
                  '${monthLabel[0].toUpperCase()}${monthLabel.substring(1)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => onChangeMonth(1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final w in weekdayHeaders)
              Expanded(
                child: Center(
                  child: Text(w, style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.85,
          ),
          itemCount: leadingBlanks + daysInMonth,
          itemBuilder: (context, idx) {
            if (idx < leadingBlanks) return const SizedBox.shrink();
            final day = idx - leadingBlanks + 1;
            final activeBook = dayBooks[day];
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: activeBook != null
                    ? Theme.of(context).colorScheme.primary
                          .withValues(alpha: 0.16)
                    : Theme.of(context).colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (activeBook != null)
                    Opacity(
                      opacity: 0.85,
                      child: BookCoverThumbnail(
                        book: activeBook,
                        width: 34,
                        height: 46,
                      ),
                    ),
                  Positioned(
                    top: 2,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: activeBook != null
                            ? Colors.black54
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: activeBook != null ? Colors.white : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
