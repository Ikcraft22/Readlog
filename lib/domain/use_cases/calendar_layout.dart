class CalendarMonthLayout {
  const CalendarMonthLayout._();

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
