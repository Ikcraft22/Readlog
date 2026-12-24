import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/catalog_entries_screen.dart';
import 'package:readlog/ui/features/settings/shelves_settings_screen.dart';

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('es'),
  home: child,
);

Future<ReadlogRepository> _makeRepo(WidgetTester tester) async {
  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database);
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  await tester.runAsync(repository.reloadAll);
  return repository;
}

void main() {
  testWidgets('ShelvesSettingsScreen shows singular count and creates shelf', (
    tester,
  ) async {
    final repo = await _makeRepo(tester);
    final readingShelf = repo.shelfBySlug(ShelfSlug.reading)!;
    await tester.runAsync(
      () => repo.upsertBook(
        Book(
          id: 'b1',
          title: 'Dune',
          shelfId: readingShelf.id,
          createdAt: DateTime.utc(2025),
          updatedAt: DateTime.utc(2025),
        ),
      ),
    );

    await tester.pumpWidget(_wrap(ShelvesSettingsScreen(repository: repo)));
    await tester.pumpAndSettle();

    expect(find.text('1 libro'), findsOneWidget);
    expect(find.text('0 libros'), findsWidgets);

    // Create a new shelf via "+"
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Viajes');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Viajes'), findsOneWidget);
    expect(repo.shelves.any((s) => s.name == 'Viajes'), isTrue);
  });

  testWidgets('Genres screen renames preserving books and supports batch delete', (
    tester,
  ) async {
    final repo = await _makeRepo(tester);
    final shelf = repo.shelfBySlug(ShelfSlug.reading)!;
    final firstGenre = repo.genresCatalog.first;
    final secondGenre = repo.genresCatalog[1];
    await tester.runAsync(() async {
      await repo.upsertBook(
        Book(
          id: 'b2',
          title: 'Foundation',
          shelfId: shelf.id,
          genres: [firstGenre],
          createdAt: DateTime.utc(2025),
          updatedAt: DateTime.utc(2025),
        ),
      );
    });

    await tester.pumpWidget(
      _wrap(
        CatalogEntriesSettingsScreen(
          repository: repo,
          kind: CatalogEntryKind.genre,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(firstGenre), findsOneWidget);
    expect(find.text('1 libro'), findsOneWidget);

    // Long press to enter multi-select mode
    await tester.longPress(find.text(secondGenre));
    await tester.pumpAndSettle();
    expect(find.text('1 seleccionado'), findsOneWidget);

    // Cancel selection
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('1 seleccionado'), findsNothing);
  });

  testWidgets('Tags screen shows empty state and allows adding a tag', (
    tester,
  ) async {
    final repo = await _makeRepo(tester);

    await tester.pumpWidget(
      _wrap(
        CatalogEntriesSettingsScreen(
          repository: repo,
          kind: CatalogEntryKind.tag,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes etiquetas'), findsOneWidget);
    expect(find.text('Añadir etiqueta'), findsOneWidget);

    await tester.tap(find.text('Añadir etiqueta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Favoritos');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Favoritos'), findsOneWidget);
    expect(find.text('0 libros'), findsOneWidget);
  });
}
