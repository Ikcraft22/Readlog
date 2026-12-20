import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/use_cases/calendar_layout.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

/// Visualización del calendario: líneas de cronología, días adyacentes y primer día.
class CalendarSettingsScreen extends StatelessWidget {
  const CalendarSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  Future<void> _update(AppSettings next) => repository.updateSettings(next);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        return SettingsPage(
          title: l10n.settingsCalendarDisplay,
          children: [
            _CalendarPreview(settings: settings),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.calendarTimelineSection,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in CalendarTimelineLines.values)
                          ChoiceChip(
                            key: ValueKey(
                              'calendar-timeline-mode-${option.name}',
                            ),
                            label: Text(_timelineLabel(context, option)),
                            selected: settings.calendarTimelineLines == option,
                            onSelected: (_) => _update(
                              settings.copyWith(calendarTimelineLines: option),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.calendarFirstDay,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final day in CalendarMonthLayout.weekdays(
                          DateTime.monday,
                        ))
                          ChoiceChip(
                            key: ValueKey('calendar-first-day-$day'),
                            label: Text(_weekdayNames(context)[day - 1]),
                            selected: settings.calendarFirstDayOfWeek == day,
                            onSelected: (_) => _update(
                              settings.copyWith(calendarFirstDayOfWeek: day),
                            ),
                          ),
                      ],
                    ),
                    SwitchListTile.adaptive(
                      key: const ValueKey('calendar-adjacent-days'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.calendarAdjacentDays),
                      value: settings.calendarShowAdjacentDays,
                      onChanged: (value) => _update(
                        settings.copyWith(calendarShowAdjacentDays: value),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

List<String> _weekdayNames(BuildContext context) {
  final l10n = context.l10n;
  return [
    l10n.monday,
    l10n.tuesday,
    l10n.wednesday,
    l10n.thursday,
    l10n.friday,
    l10n.saturday,
    l10n.sunday,
  ];
}

String _timelineLabel(BuildContext context, CalendarTimelineLines mode) {
  final l10n = context.l10n;
  return switch (mode) {
    CalendarTimelineLines.always => l10n.calendarTimelineAlways,
    CalendarTimelineLines.emptyBooksOnly => l10n.calendarTimelineEmptyBooksOnly,
    CalendarTimelineLines.never => l10n.calendarTimelineNever,
  };
}

/// Mes de ejemplo fijo: día 5 con libro con sesiones, día 12 con libro sin sesiones.
class _CalendarPreview extends StatelessWidget {
  const _CalendarPreview({required this.settings});

  final AppSettings settings;

  static const _sampleYear = 2026;
  static const _sampleMonth = 12;
  static const _sessionDay = 5;
  static const _emptyBookDay = 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cells = CalendarMonthLayout.monthCells(
      year: _sampleYear,
      month: _sampleMonth,
      firstDayOfWeek: settings.calendarFirstDayOfWeek,
      showAdjacentDays: settings.calendarShowAdjacentDays,
    );
    final names = _weekdayNames(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.calendarPreview,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final day in CalendarMonthLayout.weekdays(
                  settings.calendarFirstDayOfWeek,
                ))
                  Expanded(
                    child: Center(
                      child: Text(
                        names[day - 1].substring(0, 2),
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.1,
              children: [
                for (final date in cells) _cell(context, date),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime? date) {
    if (date == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final isSample =
        date.year == _sampleYear && date.month == _sampleMonth;
    final hasBook =
        isSample && (date.day == _sessionDay || date.day == _emptyBookDay);
    final bookHasSessions = isSample && date.day == _sessionDay;
    final drawsLine = CalendarMonthLayout.drawsTimeline(
      mode: settings.calendarTimelineLines,
      hasBook: hasBook,
      bookHasSessions: bookHasSessions,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: hasBook
            ? scheme.primary.withValues(alpha: 0.16)
            : scheme.surfaceContainerHighest.withValues(
                alpha: isSample ? 0.35 : 0.16,
              ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 2,
            left: 4,
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSample
                    ? null
                    : scheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ),
          if (drawsLine)
            Positioned(
              left: 4,
              right: 4,
              bottom: 3,
              child: Container(
                key: ValueKey(
                  'calendar-preview-timeline-${date.month}-${date.day}',
                ),
                height: 1,
                color: scheme.primary.withValues(
                  alpha: hasBook ? 0.72 : 0.22,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
