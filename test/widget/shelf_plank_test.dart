import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';
import 'package:readlog/ui/features/library/library_screen.dart';

Widget _wrapApp(Widget home) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets(
    'ShelfLedgeBar usa plank.png y aplica tinte suave del color de balda',
    (tester) async {
      const boardHex = 0xFF344E41;
      await tester.pumpWidget(
        _wrapApp(
          const Scaffold(
            body: SizedBox(
              width: 360,
              child: ShelfLedgeBar(
                boardColorHex: boardHex,
                rowHeight: 140,
                child: SizedBox(width: 80, height: 120),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final imageFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/shelf/plank.png',
      );
      expect(imageFinder, findsOneWidget);

      final image = tester.widget<Image>(imageFinder);
      expect(image.colorBlendMode, BlendMode.modulate);
      expect(
        image.color,
        Color.lerp(Colors.white, const Color(boardHex), 0.45),
      );
    },
  );

  testWidgets(
    'Las vistas portada, lomo 3D, mixta y lista funcionan sobre la estantería',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      final repository = ReadlogRepository(database: database);
      addTearDown(() async {
        repository.dispose();
        await tester.runAsync(database.close);
      });

      await tester.runAsync(() async {
        await repository.reloadAll();
        final now = DateTime.now().toUtc();
        await repository.upsertBook(
          Book(
            id: 'f1-book-1',
            title: 'Cien años de soledad',
            authors: const ['Gabriel García Márquez'],
            pageCount: 471,
            currentPage: 120,
            shelfId: 'shelf_reading',
            genres: const ['Clásicos'],
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
        await repository.upsertBook(
          Book(
            id: 'f1-book-2',
            title: 'Pedro Páramo',
            authors: const ['Juan Rulfo'],
            pageCount: 128,
            rating: 5.0,
            shelfId: 'shelf_finished',
            genres: const ['Ficción'],
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
      });

      await tester.pumpWidget(_wrapApp(LibraryScreen(repository: repository)));
      await tester.pumpAndSettle();

      // 1. Vista Portada (Leyendo visible; Terminado tras scroll)
      expect(find.byType(ShelfLedgeBar), findsAtLeastNWidgets(1));
      expect(find.text('Cien años de soledad'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pedro Páramo'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Pedro Páramo'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2. Vista Lomo 3D
      await tester.runAsync(() async {
        await repository.updateSettings(
          repository.settings.copyWith(viewMode: ShelfViewMode.spine3d),
        );
      });
      await tester.pumpAndSettle();
      expect(find.byType(ShelfLedgeBar), findsAtLeastNWidgets(1));
      expect(find.text('Pedro Páramo'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2b. Vista Lomo plano (color de portada y titulo)
      await tester.runAsync(() async {
        await repository.updateSettings(
          repository.settings.copyWith(viewMode: ShelfViewMode.spineFlat),
        );
      });
      await tester.pumpAndSettle();
      expect(find.byType(ShelfLedgeBar), findsAtLeastNWidgets(1));
      expect(find.text('Pedro Páramo'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. Vista Mixta
      await tester.runAsync(() async {
        await repository.updateSettings(
          repository.settings.copyWith(viewMode: ShelfViewMode.mixed),
        );
      });
      await tester.pumpAndSettle();
      expect(find.byType(ShelfLedgeBar), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);

      // 4. Vista Lista
      await tester.runAsync(() async {
        await repository.updateSettings(
          repository.settings.copyWith(layoutMode: ShelfLayoutMode.list),
        );
      });
      await tester.pumpAndSettle();
      expect(find.byType(ShelfLedgeBar), findsNothing);
      expect(find.text('Estado: Terminado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
