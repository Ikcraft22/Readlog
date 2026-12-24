import 'dart:io';

import 'package:drift/native.dart';
import 'package:epub_pro/epub_pro.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/ebook_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/reader/ebook_reader_screen.dart';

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

void main() {
  late Directory tempDir;
  late AppDatabase database;
  late ReadlogRepository repository;
  late EbookService ebooks;
  late String epubPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('readlog-reader-');
    database = AppDatabase(NativeDatabase.memory());
    repository = ReadlogRepository(database: database);
    await repository.reloadAll();

    epubPath = '${tempDir.path}${Platform.pathSeparator}book.epub';
    await File(epubPath).writeAsBytes([1, 2, 3]);

    ebooks = EbookService(
      ebooksDirectory: tempDir,
      parser: (bytes) async => EpubBook(
        title: 'Libro EPUB',
        chapters: const [
          EpubChapter(
            title: 'Capítulo uno',
            htmlContent: '<p>Texto del primer capítulo</p>',
          ),
          EpubChapter(
            title: 'Capítulo dos',
            htmlContent: '<p>Texto del segundo capítulo</p>',
          ),
        ],
      ),
    );

    final now = DateTime.now().toUtc();
    await repository.upsertBook(
      Book(
        id: 'ebook-1',
        title: 'Libro EPUB',
        format: BookFormat.ebook,
        shelfId: repository.shelves.first.id,
        ebookPath: epubPath,
        chaptersTotal: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    repository.dispose();
    await database.close();
    // En Windows el EPUB puede seguir abierto un instante por el I/O async
    // del lector; el temporal se limpia igual en la próxima ejecución.
    try {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    } on FileSystemException {
      // Archivo aún en uso: se omite la limpieza.
    }
  });

  testWidgets('loads the first chapter and navigates to the next', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        _wrap(
          EbookReaderScreen(
            repository: repository,
            bookId: 'ebook-1',
            ebookService: ebooks,
          ),
        ),
      );
      // _load hace I/O real (archivo + parser): se espera con retardos reales.
      for (var i = 0; i < 50; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        if (find.text('Capítulo uno').evaluate().isNotEmpty) break;
      }
    });

    expect(find.text('Capítulo uno'), findsOneWidget);
    expect(
      find.text('Texto del primer capítulo', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pump();

    expect(find.text('Capítulo dos'), findsOneWidget);
    expect(
      find.text('Texto del segundo capítulo', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('shows error when book has no EPUB', (tester) async {
    final now = DateTime.now().toUtc();
    await repository.upsertBook(
      Book(
        id: 'no-ebook',
        title: 'Sin ebook',
        shelfId: repository.shelves.first.id,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        EbookReaderScreen(
          repository: repository,
          bookId: 'no-ebook',
          ebookService: ebooks,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(EbookReaderScreen)),
    );
    expect(find.text(l10n.ebookNoEpub), findsOneWidget);
  });

  testWidgets('bookmark toggle and quote from clipboard', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Portapapeles simulado: el lector toma el texto seleccionado de ahí.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.getData') {
            return <String, dynamic>{'text': 'Una cita del capítulo'};
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(
        _wrap(
          EbookReaderScreen(
            repository: repository,
            bookId: 'ebook-1',
            ebookService: ebooks,
          ),
        ),
      );
      for (var i = 0; i < 50; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        if (find.text('Capítulo uno').evaluate().isNotEmpty) break;
      }
    });
    await tester.pump();

    // Marcador: se guarda en el capítulo actual y se puede quitar.
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pump();
    expect(repository.bookmarks, hasLength(1));
    expect(repository.bookmarks.single.chapterIndex, 0);
    expect(repository.bookmarks.single.bookId, 'ebook-1');

    await tester.tap(find.byIcon(Icons.bookmark));
    await tester.pump();
    expect(repository.bookmarks, isEmpty);

    // Cita: toma el texto del portapapeles y guarda con chapterIndex.
    await tester.tap(find.byIcon(Icons.format_quote_outlined));
    await tester.pump();
    expect(find.text('Una cita del capítulo'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(repository.quotes, hasLength(1));
    expect(repository.quotes.single.content, 'Una cita del capítulo');
    expect(repository.quotes.single.chapterIndex, 0);
  });
}
