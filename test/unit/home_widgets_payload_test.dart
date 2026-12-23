import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/services/home_widget_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/domain/use_cases/home_widgets_payload.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12);

  Book book(
    String id, {
    bool isPrivate = false,
    int? pages = 200,
    bool started = true,
    String shelfId = 'leyendo',
  }) => Book(
    id: id,
    title: 'Libro $id',
    shelfId: shelfId,
    isPrivate: isPrivate,
    pageCount: pages,
    currentPage: 50,
    startedAt: started ? DateTime(2026, 12, 21, 10) : null,
    createdAt: now,
    updatedAt: now,
  );

  Future<Map<String, Object?>> build(
    List<Book> books, {
    UserProfile? profile,
  }) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    return buildHomeWidgetsPayload(
      l10n: l10n,
      books: books,
      shelves: [
        Shelf(
          id: 'leyendo',
          name: 'Leyendo',
          slug: ShelfSlug.reading,
          updatedAt: now,
        ),
      ],
      sessions: const [],
      quotes: const [],
      goals: const [],
      profile: profile ?? const UserProfile(),
      now: now,
    );
  }

  test('progreso y temporizador usan el libro en lectura', () async {
    final payload = await build([book('a')]);
    final progress = payload['progress']! as Map;
    expect(progress['percent'], 25);
    expect(progress['route'], '/book/a');
    expect((payload['timer']! as Map)['route'], '/book/a?timer=1');
    expect((payload['streak']! as Map)['lastDay'], '2026-12-21');
  });

  test('los libros privados no llegan a la pantalla de inicio', () async {
    final payload = await build([book('secreto', isPrivate: true)]);
    expect((payload['shelf']! as Map)['books'], isEmpty);
    expect((payload['progress']! as Map)['route'], '/library');
  });

  test('solo se aceptan las rutas de los widgets', () {
    expect(HomeWidgetService.isWidgetRoute('/book/abc?timer=1'), isTrue);
    expect(HomeWidgetService.isWidgetRoute('/profile/goals'), isTrue);
    expect(HomeWidgetService.isWidgetRoute('/settings/account'), isFalse);
    expect(HomeWidgetService.isWidgetRoute('/book/a/../x'), isFalse);
  });
  test('sin libros en lectura, la estantería usa los más recientes', () async {
    final payload = await build([book('x', shelfId: 'otro')]);
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final shelf = payload['shelf']! as Map;
    expect(shelf['books'] as List, hasLength(1));
    expect(shelf['title'], l10n.widgetShelfRecent);
  });

  test('una cita personal reemplaza las citas guardadas', () async {
    final payload = await build(
      [book('a')],
      profile: const UserProfile(quoteOfTheDay: 'Mi cita'),
    );
    final items = (payload['quote']! as Map)['items'] as List;
    expect(items, hasLength(1));
    expect((items.first as Map)['text'], 'Mi cita');
  });

  test('sin páginas totales el progreso queda vacío', () async {
    final payload = await build([book('a', pages: null)]);
    final progress = payload['progress']! as Map;
    expect(progress['value'], '');
    expect(progress['percent'], 0);
  });

  test('sin fechas de actividad no hay día de racha ni calendario', () async {
    final payload = await build([book('a', started: false)]);
    expect((payload['streak']! as Map)['lastDay'], isNull);
    expect((payload['calendar']! as Map)['days'], isEmpty);
  });

  test('el selector del temporizador lista solo libros no privados', () async {
    final payload = await build([book('a'), book('b', isPrivate: true)]);
    final books = (payload['timer']! as Map)['books'] as List;
    expect(books, hasLength(1));
    expect((books.first as Map)['id'], 'a');
  });
}
