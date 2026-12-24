import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_list_tile.dart';
import 'package:readlog/ui/core/widgets/shelf_rows.dart';
import 'package:readlog/ui/features/settings/settings_screen.dart';
import 'package:readlog/ui/features/settings/shelf_display_preview.dart';
import 'package:readlog/ui/features/settings/shelf_settings_screen.dart';

Widget _wrap(Widget home) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<ReadlogRepository> _repository(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database);
  await tester.runAsync(() => repository.reloadAll());
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  return repository;
}

Future<void> _addBook(
  ReadlogRepository repository, {
  required String id,
  required String title,
  String shelfId = 'shelf_reading',
  double? rating,
  bool favorite = false,
  int currentPage = 0,
  int? pageCount = 200,
}) {
  final now = DateTime.now().toUtc();
  return repository.upsertBook(
    Book(
      id: id,
      title: title,
      authors: const ['Autora Prueba'],
      pageCount: pageCount,
      currentPage: currentPage,
      rating: rating,
      isFavorite: favorite,
      shelfId: shelfId,
      createdAt: now,
      updatedAt: now,
    ),
    cacheCover: false,
  );
}

void main() {
  testWidgets('preview shows a real shelf and controls update it live', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.runAsync(
      () => _addBook(
        repository,
        id: 'j6-book-1',
        title: 'El principito',
        currentPage: 96,
        favorite: true,
      ),
    );
    await tester.pumpWidget(_wrap(ShelfSettingsScreen(repository: repository)));
    await tester.pumpAndSettle();

    // La vista previa usa el libro real de la primera estantería con libros.
    expect(find.byType(ShelfDisplayPreview), findsOneWidget);
    expect(find.byType(ShelfRows), findsOneWidget);
    expect(find.text('El principito'), findsOneWidget);
    expect(find.text('Leyendo'), findsWidgets);

    // Modo lista: la vista previa cambia a filas y persiste el ajuste.
    await tester.tap(find.byKey(const ValueKey('shelf-layout-list')));
    await tester.pumpAndSettle();
    expect(repository.settings.layoutMode, ShelfLayoutMode.list);
    expect(find.byType(BookListTile), findsWidgets);
    expect(find.byType(ShelfRows), findsNothing);

    // Vuelta al estante y modo lomo 3D.
    await tester.tap(find.byKey(const ValueKey('shelf-layout-shelf')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shelf-view-spine3d')));
    await tester.pumpAndSettle();
    expect(repository.settings.viewMode, ShelfViewMode.spine3d);
    expect(find.byType(ShelfRows), findsOneWidget);

    // Altura y espaciado persisten.
    await tester.tap(find.byKey(const ValueKey('shelf-height-large')));
    await tester.pumpAndSettle();
    expect(repository.settings.bookHeight, BookHeightSize.large);
    await tester.tap(find.byKey(const ValueKey('shelf-spacing-large')));
    await tester.pumpAndSettle();
    expect(repository.settings.shelfSpacing, ShelfSpacing.large);

    // Interruptores de indicadores y elementos visuales.
    await tester.tap(find.byKey(const ValueKey('shelf-show-progress-reading')));
    await tester.pumpAndSettle();
    expect(repository.settings.showProgressReading, isFalse);
    await tester.tap(find.byKey(const ValueKey('shelf-show-book-count')));
    await tester.pumpAndSettle();
    expect(repository.settings.showShelfBookCount, isFalse);
    await tester.tap(find.byKey(const ValueKey('shelf-show-favorite-badges')));
    await tester.pumpAndSettle();
    expect(repository.settings.showFavoriteBadges, isFalse);

    // Madera, luz y pared.
    await tester.tap(find.byKey(const ValueKey('shelf-wood-oak')));
    await tester.pumpAndSettle();
    expect(repository.settings.shelfWoodStyle, 'oak');
    await tester.tap(find.byKey(const ValueKey('shelf-lighting-warm')));
    await tester.pumpAndSettle();
    expect(repository.settings.shelfLighting, 'warm');
    await tester.tap(find.byKey(const ValueKey('shelf-wall-brick')));
    await tester.pumpAndSettle();
    expect(repository.settings.shelfWallStyle, 'brick');
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty library falls back to varied sample books', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_wrap(ShelfSettingsScreen(repository: repository)));
    await tester.pumpAndSettle();

    // Muestra con estados variados: progreso, valoración, favorito y meta.
    expect(find.text('El jardín de los libros'), findsOneWidget);
    expect(find.text('Marea alta'), findsOneWidget);
    expect(find.byType(ShelfRows), findsOneWidget);

    // La muestra usa el estante que muestra cada estado.
    expect(find.text('Cartas sin enviar'), findsOneWidget);

    // El fondo de pared persiste (su pintado lo cubre shelf_style_f5_test).
    await tester.tap(find.byKey(const ValueKey('shelf-wall-plaster')));
    await tester.pumpAndSettle();
    expect(repository.settings.shelfWallStyle, 'plaster');
    expect(tester.takeException(), isNull);
  });

  testWidgets('shelf row subtitle summarizes the current display', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.runAsync(
      () => repository.updateSettings(
        repository.settings.copyWith(
          viewMode: ShelfViewMode.spine3d,
          layoutMode: ShelfLayoutMode.list,
          bookHeight: BookHeightSize.small,
        ),
      ),
    );
    await tester.pumpWidget(_wrap(SettingsScreen(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.text('Estantería y visualización'), findsOneWidget);
    expect(find.text('Lomo 3D · Lista · S'), findsOneWidget);
  });
}
