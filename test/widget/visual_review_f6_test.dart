import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/theme/readlog_theme.dart';
import 'package:readlog/ui/features/library/library_screen.dart';

Widget _wrapApp(Widget home, AppSettings settings) => MaterialApp(
  theme: ReadlogTheme.buildTheme(settings),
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
    'Biblioteca sin desbordes en móvil, tablet y escritorio (claro y oscuro)',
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
        // Estante propio con nombre largo y textos de libro extremos.
        await repository.upsertShelf(
          Shelf(
            id: 'f6-custom-shelf',
            name:
                'Estantería de ciencia ficción, fantasía épica y Ensayo largo',
            slug: ShelfSlug.custom,
            sortOrder: 99,
            updatedAt: now,
          ),
        );
        await repository.upsertBook(
          Book(
            id: 'f6-book-1',
            title:
                'El nombre más largo posible de un libro de fantasía heroica '
                'con un subtítulo que no termina nunca jamás en la vida',
            authors: const [
              'Autora con un Nombre Extremadamente Largo de Verdad y Apellido',
            ],
            pageCount: 1200,
            currentPage: 640,
            rating: 4.5,
            shelfId: 'shelf_reading',
            genres: const ['Fantasía', 'Ciencia ficción'],
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
        await repository.upsertBook(
          Book(
            id: 'f6-book-2',
            title: 'Rayuela',
            authors: const ['Julio Cortázar'],
            pageCount: 736,
            shelfId: 'f6-custom-shelf',
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
        await repository.upsertDecoration(
          ShelfDecoration(
            id: 'f6-deco-1',
            shelfId: 'f6-custom-shelf',
            category: 'Plantas',
            itemKey: 'plant_succulent',
            positionFraction: 1501.5,
            scale: 1.2,
            updatedAt: now,
          ),
        );
      });

      const sizes = [
        (Size(360, 640), 'móvil'),
        (Size(768, 1024), 'tablet'),
        (Size(1280, 800), 'escritorio'),
      ];
      const themes = [('midnight', 'oscuro'), ('parchment', 'claro')];

      for (final (size, sizeName) in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        for (final (preset, themeName) in themes) {
          await tester.runAsync(() async {
            await repository.updateSettings(
              repository.settings.copyWith(themePreset: preset),
            );
          });
          await tester.pumpWidget(
            _wrapApp(
              LibraryScreen(repository: repository),
              repository.settings,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'desborde o error en $sizeName / $themeName',
          );
        }
      }
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}
