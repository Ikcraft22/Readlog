import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Color, Colors;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/color_ring.dart';
import 'package:readlog/domain/use_cases/cover_color.dart';
import 'package:readlog/domain/use_cases/spine_text_color.dart';

/// PNG de 40x40: tres cuartos de `main` y un cuarto de `other`.
Uint8List _png(img.Color main, [img.Color? other]) {
  final image = img.Image(width: 40, height: 40);
  img.fill(image, color: main);
  if (other != null) {
    img.fillRect(image, x1: 0, y1: 0, x2: 39, y2: 9, color: other);
  }
  return img.encodePng(image);
}

Book _book(String id, {int? pages, String? cover, int? color}) => Book(
  id: id,
  title: 'Libro $id',
  shelfId: 'shelf',
  pageCount: pages,
  localCoverPath: cover,
  spineColorHex: color,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  test('dominantCoverColor devuelve el color que más ocupa', () {
    final bytes = _png(img.ColorRgb8(200, 30, 40), img.ColorRgb8(10, 90, 220));
    expect(dominantCoverColor(bytes), 0xFFC81E28);
  });

  test('dominantCoverColor devuelve null si no es una imagen', () {
    expect(dominantCoverColor(Uint8List.fromList(List.filled(64, 7))), isNull);
  });

  test('el anillo reparte según las páginas y cierra la vuelta', () {
    final slices = colorRingSlices([
      _book('a', pages: 100, color: 0xFFFF0000),
      _book('b', pages: 300, color: 0xFF0000FF),
    ], colorOf: (book) => book.spineColorHex!);

    expect(slices.map((s) => s.bookId), ['a', 'b']);
    expect(slices.first.start, closeTo(-math.pi / 2, 1e-9));
    expect(slices.first.sweep, closeTo(math.pi / 2, 1e-9));
    expect(slices.last.start, closeTo(0, 1e-9));
    expect(slices.last.sweep, closeTo(3 * math.pi / 2, 1e-9));
  });

  test('un libro sin páginas cuenta como el promedio', () {
    final slices = colorRingSlices([
      _book('a', pages: 200),
      _book('b'),
    ], colorOf: (_) => 0xFF000000);

    expect(slices.first.sweep, closeTo(slices.last.sweep, 1e-9));
  });

  test('colorRingSliceAt devuelve la porción tocada', () {
    final slices = colorRingSlices([
      _book('a', pages: 100, color: 0xFFFF0000),
      _book('b', pages: 300, color: 0xFF0000FF),
    ], colorOf: (book) => book.spineColorHex!);

    expect(colorRingSliceAt(slices, -math.pi / 4)!.bookId, 'a');
    expect(colorRingSliceAt(slices, math.pi / 2)!.bookId, 'b');
    expect(colorRingSliceAt(slices, -3 * math.pi / 4)!.bookId, 'b');
  });

  test('el título del lomo cambia de color solo si el blanco no se lee', () {
    const cream = Color(0xFFFFF4E0);
    expect(spineTextColor(const Color(0xFF3A5A78)), Colors.white);
    expect(spineTextColor(cream), isNot(Colors.white));
    expect(
      contrastRatio(spineTextColor(cream), cream),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('la generación por lote colorea los libros pendientes', () async {
    final dir = await Directory.systemTemp.createTemp('readlog_colors');
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(
      database: database,
      coverService: CoverStorageService(coversDirectory: dir),
    );
    addTearDown(() async {
      repository.dispose();
      await database.close();
      await dir.delete(recursive: true);
    });
    await repository.reloadAll();

    final cover = File('${dir.path}/cover.png');
    await cover.writeAsBytes(_png(img.ColorRgb8(10, 90, 220)));
    final shelfId = repository.shelves.first.id;
    await repository.upsertBook(
      _book('a', cover: cover.path).copyWith(shelfId: shelfId),
    );
    await repository.upsertBook(_book('b').copyWith(shelfId: shelfId));

    expect(repository.booksPendingCoverColor.map((b) => b.id), ['a']);
    expect(await repository.generateCoverColors(), 1);
    expect(repository.booksPendingCoverColor, isEmpty);
    expect(
      repository.books.firstWhere((b) => b.id == 'a').spineColorHex,
      0xFF0A5ADC,
    );
  });
}
