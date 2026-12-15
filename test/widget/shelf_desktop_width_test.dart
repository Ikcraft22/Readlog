import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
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
  testWidgets('En escritorio el estante se limita a 1200 px y queda centrado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          id: 'f3-book-1',
          title: 'La insoportable levedad del ser',
          authors: const ['Milan Kundera'],
          pageCount: 322,
          shelfId: 'shelf_reading',
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
      );
    });

    await tester.pumpWidget(_wrapApp(LibraryScreen(repository: repository)));
    await tester.pumpAndSettle();

    final ledge = find.byType(ShelfLedgeBar).first;
    expect(ledge, findsOneWidget);

    // La tabla ocupa como máximo la columna centrada menos el padding (16+16).
    final size = tester.getSize(ledge);
    expect(size.width, lessThanOrEqualTo(kShelfColumnMaxWidth - 32 + 0.5));
    expect(size.width, greaterThan(1000));

    // Centrada: margen izquierdo ≈ (1600 - 1200) / 2 + padding 16.
    final left = tester.getTopLeft(ledge).dx;
    expect(left, closeTo((1600 - kShelfColumnMaxWidth) / 2 + 16, 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('En móvil el estante sigue ocupando todo el ancho', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          id: 'f3-book-2',
          title: 'Rayuela',
          authors: const ['Julio Cortázar'],
          pageCount: 736,
          shelfId: 'shelf_reading',
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
      );
    });

    await tester.pumpWidget(_wrapApp(LibraryScreen(repository: repository)));
    await tester.pumpAndSettle();

    final ledge = find.byType(ShelfLedgeBar).first;
    final size = tester.getSize(ledge);
    expect(size.width, closeTo(400 - 32, 1));
    final pending = tester.takeException();
    if (pending is FlutterError) {
      for (final d in pending.diagnostics) {
        debugPrint(d.toStringDeep());
      }
    }
    expect(pending, isNull);
  });
}
