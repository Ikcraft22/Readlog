import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/cover_colors_screen.dart';

void main() {
  testWidgets('tocar el anillo muestra el libro de la porción', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });
    await tester.runAsync(() async {
      await repository.reloadAll();
      await repository.upsertBook(
        Book(
          id: 'odisea',
          title: 'La Odisea',
          pageCount: 206,
          shelfId: repository.shelves.first.id,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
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
        home: CoverColorsScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    final ring = find.byKey(const ValueKey('cover-colors-ring'));
    await tester.ensureVisible(ring);
    await tester.pumpAndSettle();
    // El título del centro; las miniaturas también muestran el título.
    final centerTitle = find.descendant(
      of: ring,
      matching: find.text('La Odisea'),
    );
    expect(centerTitle, findsNothing);
    expect(
      find.byKey(const ValueKey('cover-colors-thumb-odisea')),
      findsOneWidget,
    );

    // Borde derecho del anillo.
    await tester.tapAt(tester.getCenter(ring) + const Offset(105, 0));
    await tester.pumpAndSettle();

    expect(centerTitle, findsOneWidget);
    expect(find.text('206 páginas'), findsOneWidget);
  });
}
