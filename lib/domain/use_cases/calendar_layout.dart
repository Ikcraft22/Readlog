import '../models/goal_and_profile.dart';

class CalendarMonthLayout {
  const CalendarMonthLayout._();

  /// Decide si una celda muestra la línea de cronología.
  /// `emptyBooksOnly` dibuja solo si el día tiene libro y ese libro no tiene sesiones.
  static bool drawsTimeline({
    required CalendarTimelineLines mode,
    required bool hasBook,
    required bool bookHasSessions,
  }) => switch (mode) {
    CalendarTimelineLines.always => true,
    CalendarTimelineLines.never => false,
    CalendarTimelineLines.emptyBooksOnly => hasBook && !bookHasSessions,
  };

  static int normalizedWeekday(int firstDayOfWeek) =>
      firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday
      ? firstDayOfWeek
      : DateTime.monday;

  static List<int> weekdays(int firstDayOfWeek) {
    final first = normalizedWeekday(firstDayOfWeek);
    return List.generate(7, (index) => ((first - 1 + index) % 7) + 1);
  }

  static List<DateTime?> monthCells({
    required int year,
    required int month,
    required int firstDayOfWeek,
    required bool showAdjacentDays,
  }) {
    final firstDate = DateTime(year, month, 1);
    final weekStart = normalizedWeekday(firstDayOfWeek);
    final leadingDays = (firstDate.weekday - weekStart + 7) % 7;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final visibleDays = leadingDays + daysInMonth;
    final cellCount = showAdjacentDays
        ? ((visibleDays + 6) ~/ 7) * 7
        : visibleDays;
    final firstCell = firstDate.subtract(Duration(days: leadingDays));

    return List.generate(cellCount, (index) {
      final date = firstCell.add(Duration(days: index));
      if (!showAdjacentDays && date.month != month) return null;
      return date;
    });
  }
}
