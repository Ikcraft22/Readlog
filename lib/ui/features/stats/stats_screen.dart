import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/use_cases/stats_calculator.dart';
import '../../../l10n/context_localizations.dart';
import 'past_summaries_screen.dart';
import 'summary_image.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _selectedYear = DateTime.now().year;
  StatsFilter _filter = const StatsFilter();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final repo = widget.repository;
        final effectiveFilter = StatsFilter(
          year: _selectedYear,
          includeWishlist: _filter.includeWishlist,
          shelfIds: _filter.shelfIds,
          genres: _filter.genres,
          formats: _filter.formats,
          authors: _filter.authors,
          tags: _filter.tags,
        );
        final stats = StatsCalculator.compute(
          allBooks: repo.books,
          shelves: repo.shelves,
          sessions: repo.sessions,
          quotes: repo.quotes,
          filter: effectiveFilter,
        );

        final unlockedMilestones = stats.milestones.fold<int>(
          0,
          (s, m) => s + m.currentLevel,
        );
        final totalMilestones = stats.milestones.fold<int>(
          0,
          (s, m) => s + m.maxLevel,
        );

        // Botón "Metas": avance de la meta fijada en el perfil (o la primera).
        final goals = repo.goals;
        final pinnedGoals = goals.where((g) => g.isPinnedToProfile).toList();
        final chipGoal = pinnedGoals.isNotEmpty
            ? pinnedGoals.first
            : (goals.isNotEmpty ? goals.first : null);
        final goalsChipLabel = chipGoal == null
            ? context.l10n.goalsChip
            : context.l10n.goalsChipProgress(
                StatsCalculator.computeGoalProgress(
                  goal: chipGoal,
                  books: repo.books,
                  shelves: repo.shelves,
                  sessions: repo.sessions,
                ).round(),
                chipGoal.targetAmount.round(),
              );

        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: Text(context.l10n.statistics),
              actions: [
                ActionChip(
                  avatar: const Icon(Icons.flag_rounded, size: 16),
                  label: Text(goalsChipLabel),
                  onPressed: () => context.push('/profile/goals'),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: context.l10n.readingSummaries,
                  icon: const Icon(Icons.auto_stories_outlined),
                  onPressed: () => _openSummariesSheet(context, stats),
                ),
                IconButton(
                  tooltip: context.l10n.statisticsFilters,
                  icon: Badge(
                    isLabelVisible: _filter.hasCustomFilters,
                    child: const Icon(Icons.filter_list_rounded),
                  ),
                  onPressed: () => _openStatsFilterSheet(context),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: context.l10n.tabActivity),
                  Tab(text: context.l10n.tabMilestones),
                  Tab(text: context.l10n.tabBooks),
                  Tab(text: context.l10n.tabHistory),
                  Tab(text: context.l10n.tabInsights),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ActivityTab(
                  stats: stats,
                  selectedYear: _selectedYear,
                  onYearChanged: (y) => setState(() => _selectedYear = y),
                ),
                _MilestonesTab(
                  milestones: stats.milestones,
                  unlocked: unlockedMilestones,
                  total: totalMilestones,
                ),
                _BooksBreakdownTab(stats: stats),
                _HistoryTab(stats: stats, repo: repo),
                _InsightsTab(stats: stats, repo: repo),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSummariesSheet(
    BuildContext context,
    ReadlogStatsSnapshot stats,
  ) async {
    final now = DateTime.now();
    final monthName = DateFormat.MMMM('es').format(now);
    final cards = [
      (
        title: context.l10n.monthlySummaryTitle(monthName, now.year),
        value: context.l10n.monthlyPagesRead(stats.monthlyPages[now.month - 1]),
        detail: context.l10n.monthlySessionsStreak(
          stats.totalSessions,
          stats.currentStreakDays,
        ),
        fileName:
            'readlog_resumen_${now.year}_${now.month.toString().padLeft(2, '0')}.png',
      ),
      (
        title: context.l10n.yearlySummaryTitle(_selectedYear),
        value: context.l10n.booksFinishedCount(stats.finishedBooksCount),
        detail: context.l10n.pagesBestStreak(
          stats.totalPagesRead,
          stats.bestStreakDays,
        ),
        fileName: 'readlog_resumen_anual_$_selectedYear.png',
      ),
    ];
    final cardKeys = List.generate(cards.length, (_) => GlobalKey());

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ctx.l10n.readingSummaries,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: PageView.builder(
                itemCount: cards.length,
                itemBuilder: (ctx, i) {
                  final c = cards[i];
                  return RepaintBoundary(
                    key: cardKeys[i],
                    child: Card(
                      color: Theme.of(ctx).colorScheme.primaryContainer
                          .withValues(alpha: 0.35),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              c.title,
                              style: Theme.of(ctx).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.value,
                              style: Theme.of(ctx).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(c.detail, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 4,
                              children: [
                                IconButton(
                                  tooltip: ctx.l10n.shareSummaryImage,
                                  onPressed: () => _exportSummaryImage(
                                    ctx,
                                    cardKeys[i],
                                    c.fileName,
                                    share: true,
                                  ),
                                  icon: const Icon(Icons.image_outlined),
                                ),
                                IconButton(
                                  tooltip: ctx.l10n.saveSummaryImage,
                                  onPressed: () => _exportSummaryImage(
                                    ctx,
                                    cardKeys[i],
                                    c.fileName,
                                    share: false,
                                  ),
                                  icon: const Icon(Icons.download_outlined),
                                ),
                                TextButton.icon(
                                  onPressed: () => SharePlus.instance.share(
                                    ShareParams(
                                      text: ctx.l10n.shareSummaryText(
                                        c.title,
                                        c.value,
                                        c.detail,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.share_rounded,
                                    size: 18,
                                  ),
                                  label: Text(ctx.l10n.shareCard),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        PastSummariesScreen(repository: widget.repository),
                  ),
                );
              },
              icon: const Icon(Icons.history_rounded),
              label: Text(context.l10n.pastSummaries),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportSummaryImage(
    BuildContext context,
    GlobalKey boundaryKey,
    String fileName, {
    required bool share,
  }) async {
    final saveDialogTitle = context.l10n.saveSummaryImage;
    try {
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw const FormatException('No se encontró la tarjeta del resumen.');
      }
      final bytes = await captureSummaryPng(renderObject);
      if (share) {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(bytes, mimeType: 'image/png', name: fileName),
            ],
            fileNameOverrides: [fileName],
          ),
        );
      } else {
        await FilePicker.saveFile(
          dialogTitle: saveDialogTitle,
          fileName: fileName,
          bytes: bytes,
          mimeType: 'image/png',
        );
      }
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showSummaryImageError(context, error);
    } on UnimplementedError catch (error) {
      if (!context.mounted) return;
      _showSummaryImageError(context, error);
    } on UnsupportedError catch (error) {
      if (!context.mounted) return;
      _showSummaryImageError(context, error);
    }
  }

  void _showSummaryImageError(BuildContext context, Object error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.summaryImageError(error.toString()))),
    );
  }

  Future<void> _openStatsFilterSheet(BuildContext context) async {
    var temp = _filter;
    final repo = widget.repository;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          builder: (ctx, scrollCtrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ctx.l10n.statisticsFilters,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () =>
                          setModalState(() => temp = const StatsFilter()),
                      child: Text(ctx.l10n.reset),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ctx.l10n.includeWishlist),
                      subtitle: Text(ctx.l10n.wishlistMetricNote),
                      value: temp.includeWishlist,
                      onChanged: (v) => setModalState(
                        () => temp = StatsFilter(
                          year: temp.year,
                          includeWishlist: v,
                          shelfIds: temp.shelfIds,
                          genres: temp.genres,
                          formats: temp.formats,
                          authors: temp.authors,
                          tags: temp.tags,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ctx.l10n.shelvesFilter,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final s in repo.shelves)
                          FilterChip(
                            label: Text(s.name),
                            selected: temp.shelfIds.contains(s.id),
                            onSelected: (sel) {
                              final next = {...temp.shelfIds};
                              sel ? next.add(s.id) : next.remove(s.id);
                              setModalState(
                                () => temp = StatsFilter(
                                  year: temp.year,
                                  includeWishlist: temp.includeWishlist,
                                  shelfIds: next,
                                  genres: temp.genres,
                                  formats: temp.formats,
                                  authors: temp.authors,
                                  tags: temp.tags,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ctx.l10n.formatFilter,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final f in BookFormat.values)
                          FilterChip(
                            label: Text(f.label),
                            selected: temp.formats.contains(f.code),
                            onSelected: (sel) {
                              final next = {...temp.formats};
                              sel ? next.add(f.code) : next.remove(f.code);
                              setModalState(
                                () => temp = StatsFilter(
                                  year: temp.year,
                                  includeWishlist: temp.includeWishlist,
                                  shelfIds: temp.shelfIds,
                                  genres: temp.genres,
                                  formats: next,
                                  authors: temp.authors,
                                  tags: temp.tags,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() => _filter = temp);
                      Navigator.pop(ctx);
                    },
                    child: Text(ctx.l10n.applyStatisticsFilters),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({
    required this.stats,
    required this.selectedYear,
    required this.onYearChanged,
  });

  final ReadlogStatsSnapshot stats;
  final int selectedYear;
  final ValueChanged<int> onYearChanged;

  @override
  Widget build(BuildContext context) {
    const months = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    final maxY = [
      ...stats.monthlyPages,
      ...stats.previousYearMonthlyPages,
      10,
    ].reduce((a, b) => a > b ? a : b).toDouble();

    final yearPages = stats.monthlyPages.fold<int>(0, (a, b) => a + b);
    final prevYearPages = stats.previousYearMonthlyPages.fold<int>(
      0,
      (a, b) => a + b,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.pagesReadForYear(selectedYear),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => onYearChanged(selectedYear - 1),
                ),
                Text(
                  '$selectedYear',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => onYearChanged(selectedYear + 1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxY * 1.15,
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) => Text(
                          months[v.toInt().clamp(0, 11)],
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < 12; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: stats.monthlyPages[i].toDouble(),
                            width: 10,
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          BarChartRodData(
                            toY: stats.previousYearMonthlyPages[i].toDouble(),
                            width: 6,
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.yearComparison(
            selectedYear - 1,
            yearPages,
            prevYearPages,
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatMetricCard(
              title: context.l10n.booksInMetrics,
              value: '${stats.totalBooksFiltered}',
              icon: Icons.menu_book_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.finished,
              value: '${stats.finishedBooksCount}',
              icon: Icons.check_circle_outline,
            ),
            _StatMetricCard(
              title: context.l10n.pagesRead,
              value: '${stats.totalPagesRead}',
              icon: Icons.auto_stories_outlined,
            ),
            _StatMetricCard(
              title: context.l10n.daysRead,
              value: '${stats.daysReadCount}',
              icon: Icons.calendar_today_outlined,
            ),
            _StatMetricCard(
              title: context.l10n.averagePagesPerDay,
              value: stats.averagePagesPerDay.toStringAsFixed(1),
              icon: Icons.speed_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.sessionsBestStreak,
              value: '${stats.totalSessions} · ${stats.bestStreakDays} d',
              icon: Icons.local_fire_department_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _MilestonesTab extends StatelessWidget {
  const _MilestonesTab({
    required this.milestones,
    required this.unlocked,
    required this.total,
  });

  final List<MilestoneProgress> milestones;
  final int unlocked;
  final int total;

  @override
  Widget build(BuildContext context) {
    final next = milestones.where((m) => m.nextThreshold != null).toList()
      ..sort((a, b) => b.progressToNext.compareTo(a.progressToNext));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.l10n.milestonesCount(unlocked, total),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (next.isNotEmpty) ...[
          Card(
            color: Theme.of(context).colorScheme.primaryContainer
                .withValues(alpha: 0.25),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.nextMilestone,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${next.first.title}: ${next.first.currentValue} / ${next.first.nextThreshold} ${next.first.unit}',
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: next.first.progressToNext,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (final m in milestones)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        m.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Chip(
                        label: Text(
                          context.l10n.milestoneLevel(
                            m.currentLevel,
                            m.maxLevel,
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  Text(
                    m.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: m.progressToNext,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.nextThreshold != null
                        ? '${m.currentValue} / ${m.nextThreshold} ${m.unit}'
                        : context.l10n.milestoneCompleted(
                            m.currentValue,
                            m.unit,
                          ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BooksBreakdownTab extends StatelessWidget {
  const _BooksBreakdownTab({required this.stats});

  final ReadlogStatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatMetricCard(
              title: context.l10n.averageLength,
              value: context.l10n.pagesCount(stats.averageBookLength.round()),
              icon: Icons.straighten_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.longestBook,
              value: stats.longestBook != null
                  ? context.l10n.pagesCount(stats.longestBook!.pageCount ?? 0)
                  : '—',
              icon: Icons.height_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _DistributionCard(
          title: context.l10n.booksByGenre,
          counts: stats.genreCounts,
        ),
        _DistributionCard(
          title: context.l10n.booksByAuthor,
          counts: stats.authorCounts,
        ),
        _DistributionCard(
          title: context.l10n.formatDistribution,
          counts: stats.formatCounts,
        ),
        _DistributionCard(
          title: context.l10n.languageDistribution,
          counts: stats.languageCounts,
        ),
        _DistributionCard(
          title: context.l10n.pageCountDistribution,
          counts: stats.pageBucketCounts,
        ),
        _DistributionCard(
          title: context.l10n.ratingDistribution,
          counts: stats.ratingBucketCounts,
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.stats, required this.repo});

  final ReadlogStatsSnapshot stats;
  final ReadlogRepository repo;

  @override
  Widget build(BuildContext context) {
    final recentAdded = [...repo.books]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatMetricCard(
              title: context.l10n.averageDaysToFinish,
              value: stats.averageDaysToFinish > 0
                  ? context.l10n.daysCountFormatted(
                      stats.averageDaysToFinish.toStringAsFixed(1),
                    )
                  : '—',
              icon: Icons.timelapse_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.fastestFinish,
              value: stats.fastestFinishDays != null
                  ? context.l10n.daysCount(stats.fastestFinishDays!)
                  : '—',
              icon: Icons.bolt_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.mostPagesInDay,
              value: context.l10n.pagesCount(stats.mostPagesInADay),
              icon: Icons.trending_up_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.shortestBook,
              value: stats.shortestBook != null
                  ? context.l10n.pagesCount(stats.shortestBook!.pageCount ?? 0)
                  : '—',
              icon: Icons.compress_rounded,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          context.l10n.recentlyAdded,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final b in recentAdded.take(6))
          ListTile(
            title: Text(b.title),
            subtitle: Text(b.primaryAuthor),
            trailing: Text(
              DateFormat('dd/MM/yyyy').format(b.createdAt.toLocal()),
            ),
            onTap: () => context.push('/book/${b.id}'),
          ),
      ],
    );
  }
}

class _InsightsTab extends StatelessWidget {
  const _InsightsTab({required this.stats, required this.repo});

  final ReadlogStatsSnapshot stats;
  final ReadlogRepository repo;

  @override
  Widget build(BuildContext context) {
    final speed = stats.estimatedPagesPerHour > 0
        ? stats.estimatedPagesPerHour
        : repo.settings.readingSpeedPagesPerHour.toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatMetricCard(
              title: context.l10n.readingSpeed,
              value: context.l10n.pagesPerHour(speed.toStringAsFixed(0)),
              icon: Icons.speed_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.averageRating,
              value: stats.averageRating != null
                  ? context.l10n.ratingStars(
                      stats.averageRating!.toStringAsFixed(2),
                    )
                  : '—',
              icon: Icons.star_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.chaptersRead,
              value: context.l10n.chapterCount(stats.totalChaptersRead),
              icon: Icons.menu_book_outlined,
            ),
            _StatMetricCard(
              title: context.l10n.abandonmentRate,
              value: '${stats.abandonmentRatePercent.toStringAsFixed(1)}%',
              icon: Icons.pause_circle_outline_rounded,
            ),
            _StatMetricCard(
              title: context.l10n.abandonedBooks,
              value: context.l10n.abandonedBooksSummary(
                stats.abandonedBooksCount,
                stats.startedBooksCount,
              ),
              icon: Icons.bookmark_remove_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatMetricCard extends StatelessWidget {
  const _StatMetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 175,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({required this.title, required this.counts});

  final String title;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final entries = counts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (s, e) => s + e.value);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Text(context.l10n.notEnoughData)
            else
              for (final e in entries.take(8))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(e.key, overflow: TextOverflow.ellipsis),
                          ),
                          Text(
                            '${e.value} (${total == 0 ? 0 : ((e.value / total) * 100).round()}%)',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: total == 0 ? 0 : e.value / total,
                        minHeight: 5,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
