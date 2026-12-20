import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/use_cases/past_summaries.dart';
import '../../../domain/use_cases/stats_calculator.dart';
import '../../../l10n/context_localizations.dart';
import 'summary_image.dart';

/// Lista de meses y años anteriores con actividad. Cada uno abre su resumen.
class PastSummariesScreen extends StatelessWidget {
  const PastSummariesScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final now = DateTime.now();
        final activity = _activityDates(repository);
        final months = PastSummaryPeriods.months(activity: activity, now: now);
        final years = PastSummaryPeriods.years(activity: activity, now: now);

        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.pastSummaries)),
          body: months.isEmpty && years.isEmpty
              ? Center(child: Text(context.l10n.pastSummariesEmpty))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (months.isNotEmpty) ...[
                      Text(
                        context.l10n.pastSummariesMonths,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      for (final month in months)
                        ListTile(
                          key: ValueKey('past-month-${month.year}-${month.month}'),
                          leading: const Icon(Icons.calendar_month_outlined),
                          title: Text(_monthTitle(context, month)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openMonth(context, month),
                        ),
                      const SizedBox(height: 16),
                    ],
                    if (years.isNotEmpty) ...[
                      Text(
                        context.l10n.pastSummariesYears,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      for (final year in years)
                        ListTile(
                          key: ValueKey('past-year-$year'),
                          leading: const Icon(Icons.event_note_outlined),
                          title: Text('$year'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openYear(context, year),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Iterable<DateTime> _activityDates(ReadlogRepository repo) sync* {
    for (final session in repo.sessions) {
      if (session.deletedAt == null) yield session.startedAt.toLocal();
    }
    for (final book in repo.books) {
      if (book.deletedAt == null && book.finishedAt != null) {
        yield book.finishedAt!.toLocal();
      }
    }
  }

  String _monthTitle(BuildContext context, DateTime month) {
    final name = DateFormat.MMMM(
      Localizations.localeOf(context).languageCode,
    ).format(month);
    return context.l10n.monthlySummaryTitle(name, month.year);
  }

  Future<void> _openMonth(BuildContext context, DateTime month) {
    final stats = _statsForYear(month.year);
    final sessions = repository.sessions.where(
      (s) =>
          s.deletedAt == null &&
          s.startedAt.toLocal().year == month.year &&
          s.startedAt.toLocal().month == month.month,
    ).length;
    final books = repository.books.where(
      (b) =>
          b.deletedAt == null &&
          b.finishedAt != null &&
          b.finishedAt!.toLocal().year == month.year &&
          b.finishedAt!.toLocal().month == month.month,
    ).length;
    final pages = stats.monthlyPages[month.month - 1];
    final monthText = DateFormat.MMMM(
      Localizations.localeOf(context).languageCode,
    ).format(month);
    return _showCard(
      context,
      title: context.l10n.monthlySummaryTitle(monthText, month.year),
      value: context.l10n.monthlyPagesRead(pages),
      detail: context.l10n.pastMonthDetail('$sessions', '$books'),
      fileName:
          'readlog_resumen_${month.year}_${month.month.toString().padLeft(2, '0')}.png',
    );
  }

  Future<void> _openYear(BuildContext context, int year) {
    final stats = _statsForYear(year);
    return _showCard(
      context,
      title: context.l10n.yearlySummaryTitle(year),
      value: context.l10n.booksFinishedCount(stats.finishedBooksCount),
      detail: context.l10n.pagesBestStreak(
        stats.totalPagesRead,
        stats.bestStreakDays,
      ),
      fileName: 'readlog_resumen_anual_$year.png',
    );
  }

  ReadlogStatsSnapshot _statsForYear(int year) => StatsCalculator.compute(
    allBooks: repository.books,
    shelves: repository.shelves,
    sessions: repository.sessions,
    quotes: repository.quotes,
    filter: StatsFilter(year: year),
  );

  Future<void> _showCard(
    BuildContext context, {
    required String title,
    required String value,
    required String detail,
    required String fileName,
  }) {
    final boundaryKey = GlobalKey();
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: boundaryKey,
              child: Card(
                color: Theme.of(ctx).colorScheme.primaryContainer
                    .withValues(alpha: 0.35),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: Theme.of(ctx).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        value,
                        style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(detail, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                IconButton(
                  tooltip: ctx.l10n.shareSummaryImage,
                  onPressed: () => _export(
                    ctx,
                    boundaryKey,
                    fileName,
                    share: true,
                  ),
                  icon: const Icon(Icons.image_outlined),
                ),
                IconButton(
                  tooltip: ctx.l10n.saveSummaryImage,
                  onPressed: () => _export(
                    ctx,
                    boundaryKey,
                    fileName,
                    share: false,
                  ),
                  icon: const Icon(Icons.download_outlined),
                ),
                TextButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: ctx.l10n.shareSummaryText(title, value, detail),
                    ),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(ctx.l10n.shareCard),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.summaryImageError(error.toString()))),
      );
    }
  }
}
