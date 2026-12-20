/// Periodos anteriores al actual que tienen actividad de lectura.
abstract final class PastSummaryPeriods {
  /// Meses (primer día, orden descendente) con actividad antes de [now].
  static List<DateTime> months({
    required Iterable<DateTime> activity,
    required DateTime now,
  }) {
    final current = DateTime(now.year, now.month);
    final result = <DateTime>{
      for (final date in activity)
        if (DateTime(date.year, date.month).isBefore(current))
          DateTime(date.year, date.month),
    }.toList();
    result.sort((a, b) => b.compareTo(a));
    return result;
  }

  /// Años (orden descendente) con actividad antes del año de [now].
  static List<int> years({
    required Iterable<DateTime> activity,
    required DateTime now,
  }) {
    final result = <int>{
      for (final date in activity)
        if (date.year < now.year) date.year,
    }.toList();
    result.sort((a, b) => b.compareTo(a));
    return result;
  }
}
