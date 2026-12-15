import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/library_deduplicator.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/library/library_tidy_screen.dart';

Book _book(String id, String author) {
  final now = DateTime.now().toUtc();
  return Book(
    id: id,
    title: 'Libro $id',
    authors: [author],
    shelfId: 'shelf_reading',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('con igual longitud gana la variante con tildes', () {
    final suggestions = LibraryDeduplicator.analyze([
      _book('a', 'Gabriel Garcia Marquez'),
      _book('b', 'Gabriel García Márquez'),
    ]);
    final author = suggestions.singleWhere((s) => s.kind == 'author');
    expect(author.canonicalValue, 'Gabriel García Márquez');
  });

  testWidgets('unifica autores tras confirmar y permite deshacer', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.runAsync(() async {
      await repository.reloadAll();
      await repository.upsertBook(
        _book('a', 'G. García Márquez'),
        cacheCover: false,
      );
      await repository.upsertBook(
        _book('b', 'G García Marquez'),
        cacheCover: false,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LibraryTidyScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Autor: G. García Márquez'), findsOneWidget);

    await tester.tap(find.text('Aplicar cambios (1)'));
    await tester.pumpAndSettle();
    final dialogButton = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Aplicar cambios (1)'),
    );
    await tester.tap(dialogButton);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();

    expect(repository.books.map((b) => b.authors.single).toSet(), {
      'G. García Márquez',
    });
    expect(find.text('Libros actualizados: 1'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();

    expect(repository.books.map((b) => b.authors.single).toSet(), {
      'G. García Márquez',
      'G García Marquez',
    });
  });
}
