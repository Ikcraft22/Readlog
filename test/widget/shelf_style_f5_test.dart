import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/core/constants/catalogs.dart';
import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';
import 'package:readlog/ui/core/widgets/shelf_style_controls.dart';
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
  group('resolveBoardColorHex', () {
    test('per_shelf conserva el color de la balda', () {
      expect(
        ReadlogCatalogs.resolveBoardColorHex('per_shelf', 0xFF123456),
        0xFF123456,
      );
    });

    test('un preset global sustituye al color de la balda', () {
      expect(
        ReadlogCatalogs.resolveBoardColorHex('oak', 0xFF123456),
        0xFF6D4C3D,
      );
    });

    test('un id desconocido vuelve al color de la balda', () {
      expect(
        ReadlogCatalogs.resolveBoardColorHex('roble', 0xFF123456),
        0xFF123456,
      );
    });
  });

  testWidgets('ShelfStyleControls actualiza madera, luz y pared', (
    tester,
  ) async {
    AppSettings? result;
    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: ShelfStyleControls(
            settings: const AppSettings(),
            onChanged: (s) => result = s,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('shelf-wood-oak')));
    expect(result?.shelfWoodStyle, 'oak');

    await tester.tap(find.byKey(const ValueKey('shelf-lighting-warm')));
    expect(result?.shelfLighting, 'warm');

    await tester.tap(find.byKey(const ValueKey('shelf-wall-brick')));
    expect(result?.shelfWallStyle, 'brick');
    expect(tester.takeException(), isNull);
  });

  testWidgets('ShelfWallBackdrop pinta solo con un fondo elegido', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        const Scaffold(
          body: ShelfWallBackdrop(
            wallStyle: 'brick',
            child: SizedBox(width: 300, height: 200, child: Text('estante')),
          ),
        ),
      ),
    );
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('estante'), findsOneWidget);

    await tester.pumpWidget(
      _wrapApp(
        const Scaffold(
          body: ShelfWallBackdrop(
            wallStyle: 'none',
            child: SizedBox(width: 300, height: 200, child: Text('estante')),
          ),
        ),
      ),
    );
    expect(find.text('estante'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('La biblioteca aplica madera global, luz y fondo de pared', (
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
      final now = DateTime.now().toUtc();
      await repository.upsertBook(
        Book(
          id: 'f5-book-1',
          title: 'El principito',
          authors: const ['Antoine de Saint-Exupéry'],
          pageCount: 96,
          shelfId: 'shelf_reading',
          createdAt: now,
          updatedAt: now,
        ),
        cacheCover: false,
      );
      await repository.updateSettings(
        repository.settings.copyWith(
          shelfWoodStyle: 'oak',
          shelfLighting: 'warm',
          shelfWallStyle: 'brick',
        ),
      );
    });

    await tester.pumpWidget(_wrapApp(LibraryScreen(repository: repository)));
    await tester.pumpAndSettle();

    // Fondo de pared aplicado detrás de las estanterías.
    expect(find.byType(ShelfWallBackdrop), findsOneWidget);

    // La tabla usa el color de madera global (roble), no el de la balda.
    final plankImage = tester.widget<Image>(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/shelf/plank.png',
      ),
    );
    expect(
      plankImage.color,
      Color.lerp(Colors.white, const Color(0xFF6D4C3D), 0.45),
    );
    expect(tester.takeException(), isNull);
  });
}
