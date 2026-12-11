import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/library/library_catalog_manager.dart';

void main() {
  test('catalog changes survive reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp(
      'readlog-catalog-persistence-test-',
    );
    final databaseFile = File(
      '${directory.path}${Platform.pathSeparator}readlog.sqlite',
    );
    var database = AppDatabase(NativeDatabase(databaseFile));
    var repository = ReadlogRepository(database: database);
    try {
      await repository.reloadAll();
      await repository.createCustomShelf('Estante persistente');
      await repository.addCustomGenre('Género persistente');
      await repository.addCustomTag('Etiqueta persistente');

      final customShelf = repository.shelves.singleWhere(
        (shelf) => shelf.name == 'Estante persistente',
      );
      await repository.upsertShelf(customShelf.copyWith(isHidden: true));
      final reordered = List<Shelf>.of(repository.shelves)
        ..removeWhere((shelf) => shelf.id == customShelf.id)
        ..insert(0, customShelf);
      await repository.reorderShelves(reordered);

      repository.dispose();
      await database.close();
      database = AppDatabase(NativeDatabase(databaseFile));
      repository = ReadlogRepository(database: database);
      await repository.reloadAll();

      expect(repository.shelves.first.id, customShelf.id);
      expect(
        repository.shelves
            .singleWhere((shelf) => shelf.id == customShelf.id)
            .isHidden,
        isTrue,
      );
      expect(repository.genresCatalog, contains('Género persistente'));
      expect(repository.tagsCatalog, contains('Etiqueta persistente'));
    } finally {
      repository.dispose();
      await database.close();
      await directory.delete(recursive: true);
    }
  });

  testWidgets('catalog manager edits and persists shelves, genres and tags', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });
    await tester.runAsync(repository.reloadAll);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LibraryCatalogManager(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    await _createNamedEntry(tester, 'Archivo');

    var shelf = repository.shelves.singleWhere(
      (item) => item.name == 'Archivo',
    );
    final hiddenShelfId = repository.shelfBySlug(ShelfSlug.reading)!.id;
    final book = Book(
      id: 'catalog-manager-book',
      title: 'Libro de catálogos',
      shelfId: shelf.id,
      genres: const ['Fantasía'],
      tags: const ['Club'],
      createdAt: DateTime.utc(2025),
      updatedAt: DateTime.utc(2025),
    );
    await tester.runAsync(() async {
      await repository.upsertBook(book, cacheCover: false);
    });

    await tester.ensureVisible(find.text('Archivo'));
    final shelfRow = find
        .ancestor(of: find.text('Archivo'), matching: find.byType(ListTile))
        .first;
    await tester.tap(
      find.descendant(
        of: shelfRow,
        matching: find.byTooltip('Ocultar estante'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      repository.shelves.singleWhere((item) => item.id == shelf.id).isHidden,
      isTrue,
    );
    final hiddenSystemShelfRow = find
        .ancestor(
          of: find.text(
            repository.shelves
                .singleWhere((item) => item.id == hiddenShelfId)
                .name,
          ),
          matching: find.byType(ListTile),
        )
        .first;
    await tester.ensureVisible(hiddenSystemShelfRow);
    await tester.tap(
      find.descendant(
        of: hiddenSystemShelfRow,
        matching: find.byTooltip('Ocultar estante'),
      ),
    );
    await tester.pumpAndSettle();

    await _openRowMenu(tester, 'Archivo', listKey: 'shelf-catalog-list');
    await tester.tap(find.text('Renombrar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Archivo personal');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    shelf = repository.shelves.singleWhere((item) => item.id == shelf.id);
    expect(shelf.name, 'Archivo personal');

    final reorderedShelves = List<Shelf>.of(repository.shelves)
      ..removeWhere((item) => item.id == shelf.id)
      ..insert(0, shelf);
    await tester.runAsync(() => repository.reorderShelves(reorderedShelves));
    await tester.pumpAndSettle();
    expect(repository.shelves.first.id, shelf.id);

    await tester.tap(find.text('Géneros'));
    await tester.pumpAndSettle();
    await _createNamedEntry(tester, 'Biografía local');
    await tester.runAsync(() async {
      await repository.batchUpdateBooks(
        [book.id],
        (current) =>
            current.copyWith(genres: [...current.genres, 'Biografía local']),
      );
    });
    await tester.pumpAndSettle();
    await _openRowMenu(
      tester,
      'Biografía local',
      listKey: 'genre-catalog-list',
    );
    await tester.tap(find.text('Renombrar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Biografía y ensayo');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(repository.genresCatalog, contains('Biografía y ensayo'));
    expect(repository.books.single.genres, contains('Biografía y ensayo'));

    await _openRowMenu(
      tester,
      'Biografía y ensayo',
      listKey: 'genre-catalog-list',
    );
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(repository.genresCatalog, isNot(contains('Biografía y ensayo')));
    expect(
      repository.books.single.genres,
      isNot(contains('Biografía y ensayo')),
    );

    await tester.tap(find.text('Etiquetas'));
    await tester.pumpAndSettle();
    await _createNamedEntry(tester, 'Notas');
    await tester.runAsync(() async {
      await repository.batchUpdateBooks([
        book.id,
      ], (current) => current.copyWith(tags: [...current.tags, 'Notas']));
    });
    await tester.pumpAndSettle();
    await _openRowMenu(tester, 'Notas', listKey: 'tag-catalog-list');
    await tester.tap(find.text('Renombrar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ideas');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(repository.tagsCatalog, contains('Ideas'));
    expect(repository.books.single.tags, contains('Ideas'));

    await _openRowMenu(tester, 'Ideas', listKey: 'tag-catalog-list');
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(repository.tagsCatalog, isNot(contains('Ideas')));
    expect(repository.books.single.tags, isNot(contains('Ideas')));

    await tester.tap(find.text('Estantes'));
    await tester.pumpAndSettle();
    await _openRowMenu(
      tester,
      'Archivo personal',
      listKey: 'shelf-catalog-list',
    );
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Su único libro'), findsOneWidget);
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(repository.shelves.any((item) => item.id == shelf.id), isFalse);
    expect(
      repository.books.single.shelfId,
      repository.shelfBySlug(ShelfSlug.toRead)!.id,
    );
  });
}

Future<void> _createNamedEntry(WidgetTester tester, String name) async {
  await tester.tap(find.byIcon(Icons.add_rounded));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), name);
  await tester.tap(find.text('Guardar'));
  await tester.pumpAndSettle();
}

Future<void> _openRowMenu(
  WidgetTester tester,
  String title, {
  required String listKey,
}) async {
  final scrollable = find.descendant(
    of: find.byKey(ValueKey(listKey)),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(find.text(title), 80, scrollable: scrollable);
  final row = find
      .ancestor(of: find.text(title), matching: find.byType(ListTile))
      .first;
  final menu = find.descendant(
    of: row,
    matching: find.byWidgetPredicate((widget) => widget is PopupMenuButton),
  );
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
}
