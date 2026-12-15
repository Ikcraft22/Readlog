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
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';
import 'package:readlog/ui/core/widgets/shelf_rows.dart';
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
    'F2: libros y decoraciones legacy comparten fila y soportan arrastrar y redimensionar',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      final repository = ReadlogRepository(database: database);

      addTearDown(() async {
        repository.dispose();
        await tester.runAsync(database.close);
      });

      final now = DateTime.utc(2026, 12, 15);
      await tester.runAsync(() async {
        await repository.reloadAll();
        await repository.upsertBook(
          Book(
            id: 'f2-book-1',
            title: 'El aleph',
            authors: const ['Jorge Luis Borges'],
            pageCount: 200,
            shelfId: 'shelf_reading',
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
        // Posiciones heredadas (0..1) anteriores a la migración ordinal.
        await repository.upsertDecoration(
          ShelfDecoration(
            id: 'f2-deco-old-1',
            shelfId: 'shelf_reading',
            category: 'Plantas',
            itemKey: 'plant_monstera',
            positionFraction: 0.2,
            scale: 1.0,
            updatedAt: now,
          ),
        );
        await repository.upsertDecoration(
          ShelfDecoration(
            id: 'f2-deco-old-2',
            shelfId: 'shelf_reading',
            category: 'Comida',
            itemKey: 'food_coffee',
            positionFraction: 0.8,
            scale: 1.0,
            updatedAt: now,
          ),
        );
      });

      await tester.pumpWidget(_wrapApp(LibraryScreen(repository: repository)));
      await tester.pumpAndSettle();

      // Solo hay una tabla de madera para Leyendo (libros y decoraciones en la misma fila).
      expect(find.byType(ShelfLedgeBar), findsOneWidget);
      expect(find.byType(ShelfRows), findsOneWidget);

      final bookRect = tester.getRect(
        find.byKey(const ValueKey('book-f2-book-1')),
      );
      final deco1Rect = tester.getRect(
        find.byKey(const ValueKey('deco-f2-deco-old-1')),
      );
      final deco2Rect = tester.getRect(
        find.byKey(const ValueKey('deco-f2-deco-old-2')),
      );

      // Misma fila/base sobre la tabla y orden relativo conservado (book < 0.2 < 0.8).
      expect(bookRect.bottom, closeTo(deco1Rect.bottom, 1.0));
      expect(bookRect.bottom, closeTo(deco2Rect.bottom, 1.0));
      expect(bookRect.right, lessThan(deco1Rect.left));
      expect(deco1Rect.right, lessThan(deco2Rect.left));

      // Redimensionar tocando la decoración 1 y moviendo el Slider.
      await tester.tap(find.byKey(const ValueKey('deco-f2-deco-old-1')));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsOneWidget);
      await tester.drag(find.byType(Slider), const Offset(120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      final resized = repository.decorations.firstWhere(
        (d) => d.id == 'f2-deco-old-1',
      );
      expect(resized.scale, greaterThan(1.0));
      expect(resized.positionFraction, closeTo(0.2, 0.001));

      // Activar modo edición y arrastrar decoración 2 al hueco inicial (antes del libro).
      await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar rincones'));
      await tester.pumpAndSettle();

      final start = tester.getCenter(
        find.byKey(const ValueKey('deco-f2-deco-old-2')),
      );
      final targetGap = tester.getCenter(find.byKey(const ValueKey('gap-0')));
      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 700));
      await gesture.moveTo(targetGap);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      final moved = repository.decorations.firstWhere(
        (d) => d.id == 'f2-deco-old-2',
      );
      expect(moved.positionFraction, lessThan(1001.0));
      expect(moved.positionFraction, greaterThanOrEqualTo(500.0));
    },
  );

  test(
    'F2: tamaño y posición de decoraciones persisten tras reabrir la base',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('readlog-f2-db-');
      final dbFile = File(
        '${tempDir.path}${Platform.pathSeparator}readlog.sqlite',
      );
      final now = DateTime.utc(2026, 12, 15);

      final db = AppDatabase(NativeDatabase(dbFile));
      final repo = ReadlogRepository(database: db);
      try {
        await repo.reloadAll();
        await repo.upsertDecoration(
          ShelfDecoration(
            id: 'deco-persist-1',
            shelfId: 'shelf_reading',
            category: 'Plantas',
            itemKey: 'plant_monstera',
            positionFraction: 0.35,
            scale: 1.65,
            updatedAt: now,
          ),
        );
        await repo.upsertDecoration(
          ShelfDecoration(
            id: 'deco-persist-2',
            shelfId: 'shelf_reading',
            category: 'Comida',
            itemKey: 'food_coffee',
            positionFraction: 1000.5,
            scale: 1.2,
            updatedAt: now,
          ),
        );
      } finally {
        repo.dispose();
        await db.close();
      }

      final reopenedDb = AppDatabase(NativeDatabase(dbFile));
      final reopenedRepo = ReadlogRepository(database: reopenedDb);
      try {
        await reopenedRepo.reloadAll();
        final d1 = reopenedRepo.decorations.firstWhere(
          (d) => d.id == 'deco-persist-1',
        );
        final d2 = reopenedRepo.decorations.firstWhere(
          (d) => d.id == 'deco-persist-2',
        );
        expect(d1.positionFraction, closeTo(0.35, 0.001));
        expect(d1.scale, closeTo(1.65, 0.001));
        expect(d2.positionFraction, closeTo(1000.5, 0.001));
        expect(d2.scale, closeTo(1.2, 0.001));
      } finally {
        reopenedRepo.dispose();
        await reopenedDb.close();
        await tempDir.delete(recursive: true);
      }
    },
  );
}
