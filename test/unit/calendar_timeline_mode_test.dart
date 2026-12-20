import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/use_cases/calendar_layout.dart';

void main() {
  group('drawsTimeline', () {
    test('siempre dibuja en cualquier celda', () {
      for (final hasBook in [true, false]) {
        for (final has in [true, false]) {
          expect(
            CalendarMonthLayout.drawsTimeline(
              mode: CalendarTimelineLines.always,
              hasBook: hasBook,
              bookHasSessions: has,
            ),
            isTrue,
          );
        }
      }
    });

    test('nunca no dibuja nunca', () {
      expect(
        CalendarMonthLayout.drawsTimeline(
          mode: CalendarTimelineLines.never,
          hasBook: true,
          bookHasSessions: false,
        ),
        isFalse,
      );
    });

    test('solo libros sin entradas dibuja únicamente con libro sin sesiones', () {
      bool draws({required bool hasBook, required bool bookHasSessions}) =>
          CalendarMonthLayout.drawsTimeline(
            mode: CalendarTimelineLines.emptyBooksOnly,
            hasBook: hasBook,
            bookHasSessions: bookHasSessions,
          );

      expect(draws(hasBook: true, bookHasSessions: false), isTrue);
      expect(draws(hasBook: true, bookHasSessions: true), isFalse);
      expect(draws(hasBook: false, bookHasSessions: false), isFalse);
    });
  });

  group('AppSettings.calendarTimelineLines', () {
    test('por defecto es siempre', () {
      expect(
        AppSettings.fromJson(const {}).calendarTimelineLines,
        CalendarTimelineLines.always,
      );
    });

    test('migra el booleano antiguo: true a siempre, false a nunca', () {
      expect(
        AppSettings.fromJson(const {
          'calendarShowTimelineLines': true,
        }).calendarTimelineLines,
        CalendarTimelineLines.always,
      );
      expect(
        AppSettings.fromJson(const {
          'calendarShowTimelineLines': false,
        }).calendarTimelineLines,
        CalendarTimelineLines.never,
      );
    });

    test('el modo nuevo tiene prioridad sobre el booleano antiguo', () {
      expect(
        AppSettings.fromJson(const {
          'calendarShowTimelineLines': false,
          'calendarTimelineLines': 'emptyBooksOnly',
        }).calendarTimelineLines,
        CalendarTimelineLines.emptyBooksOnly,
      );
    });

    test('el modo sobrevive a toJson y fromJson', () {
      final original = const AppSettings().copyWith(
        calendarTimelineLines: CalendarTimelineLines.emptyBooksOnly,
      );
      final restored = AppSettings.fromJson(original.toJson());
      expect(
        restored.calendarTimelineLines,
        CalendarTimelineLines.emptyBooksOnly,
      );
      expect(restored.toJson().containsKey('calendarShowTimelineLines'), isFalse);
    });
  });
}
