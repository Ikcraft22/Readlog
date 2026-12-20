import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/use_cases/past_summaries.dart';

void main() {
  final now = DateTime(2026, 12, 20, 14);

  test('lists only months before the current one, newest first', () {
    final months = PastSummaryPeriods.months(
      now: now,
      activity: [
        DateTime(2026, 12, 3),
        DateTime(2026, 11, 30),
        DateTime(2026, 11, 1),
        DateTime(2026, 2, 14),
      ],
    );
    expect(months, [
      DateTime(2026, 11),
      DateTime(2026, 2),
    ]);
  });

  test('lists only years before the current one, newest first', () {
    final years = PastSummaryPeriods.years(
      now: now,
      activity: [
        DateTime(2026, 3, 1),
        DateTime(2024, 6, 1),
        DateTime(2025, 1, 1),
        DateTime(2025, 12, 31),
      ],
    );
    expect(years, [2025, 2024]);
  });

  test('no activity gives empty lists', () {
    expect(PastSummaryPeriods.months(activity: const [], now: now), isEmpty);
    expect(PastSummaryPeriods.years(activity: const [], now: now), isEmpty);
  });
}
