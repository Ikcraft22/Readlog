import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/data/services/spine_image_editor.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/book_detail/spine_image_editor_dialog.dart';

void main() {
  test('spine image processing rotates, crops and adjusts color', () {
    final source = _sampleImage();
    final edited = SpineImageEditor.process(
      sourceBytes: source,
      quarterTurns: 1,
      cropInset: 0.1,
      brightness: 1.2,
      saturation: 0,
    );
    final decoded = img.decodeImage(edited)!;

    expect(decoded.width, 48);
    expect(decoded.height, 80);
    expect(SpineImageEditor.averageColor(edited), isA<int>());
  });

  test('invalid spine image data reports a format error', () {
    expect(
      () => SpineImageEditor.process(
        sourceBytes: Uint8List.fromList([1, 2, 3]),
        quarterTurns: 0,
        cropInset: 0,
        brightness: 1,
        saturation: 1,
      ),
      throwsFormatException,
    );
  });

  test(
    'edited spine image path persists after reopening the database',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-spine-persistence-',
      );
      final coversDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}covers',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}readlog.sqlite',
      );
      final coverService = CoverStorageService(
        coversDirectory: coversDirectory,
      );
      var database = AppDatabase(NativeDatabase(file));
      var repository = ReadlogRepository(
        database: database,
        coverService: coverService,
      );
      try {
        await repository.reloadAll();
        final now = DateTime.utc(2025, 2, 1);
        final savedPath = await coverService.persistSpineImageBytes(
          SpineImageEditor.process(
            sourceBytes: _sampleImage(),
            quarterTurns: 0,
            cropInset: 0,
            brightness: 1,
            saturation: 1,
          ),
          'spine-persist-book',
        );
        await repository.upsertBook(
          Book(
            id: 'spine-persist-book',
            title: 'Lomo persistente',
            localSpinePath: savedPath,
            spineColorHex: SpineImageEditor.averageColor(
              await File(savedPath).readAsBytes(),
            ),
            shelfId: repository.shelfBySlug(ShelfSlug.reading)!.id,
            createdAt: now,
            updatedAt: now,
          ),
          cacheCover: false,
        );
        repository.dispose();
        await database.close();

        database = AppDatabase(NativeDatabase(file));
        repository = ReadlogRepository(
          database: database,
          coverService: coverService,
        );
        await repository.reloadAll();

        expect(repository.books.single.localSpinePath, savedPath);
        expect(await File(savedPath).exists(), isTrue);
      } finally {
        repository.dispose();
        await database.close();
        await directory.delete(recursive: true);
      }
    },
  );

  testWidgets('spine editor applies rotation before saving', (tester) async {
    final source = _sampleImage();
    Future<Uint8List?>? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => result = showDialog<Uint8List>(
                context: context,
                builder: (_) => SpineImageEditorDialog(sourceBytes: source),
              ),
              child: const Text('Abrir editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir editor'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Girar 90°').last);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    final savedBytes = await result!;
    expect(savedBytes, isNotNull);
    final savedImage = img.decodeImage(savedBytes!)!;
    expect(savedImage.width, 60);
    expect(savedImage.height, 100);
  });
}

Uint8List _sampleImage() {
  final image = img.Image(width: 100, height: 60);
  img.fill(image, color: img.ColorRgb8(180, 60, 30));
  return Uint8List.fromList(img.encodePng(image));
}
