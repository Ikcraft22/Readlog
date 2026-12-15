import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/core/constants/catalogs.dart';

/// Lee ancho y alto de un PNG desde su cabecera IHDR.
({int width, int height}) _pngSize(File file) {
  final bytes = file.readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  return (width: data.getUint32(16), height: data.getUint32(20));
}

void main() {
  test('el PNG de cada decoración coincide con su proporción', () {
    for (final list in ReadlogCatalogs.decorationCategories.values) {
      for (final item in list) {
        final file = File(item.assetPath);
        expect(file.existsSync(), isTrue, reason: '${item.assetPath} falta');
        final size = _pngSize(file);
        expect(
          size.width / size.height,
          closeTo(item.aspect, 0.01),
          reason: 'aspect de ${item.key} no coincide con su PNG',
        );
      }
    }
  });

  test('decorationByKey encuentra cada clave', () {
    for (final list in ReadlogCatalogs.decorationCategories.values) {
      for (final item in list) {
        expect(ReadlogCatalogs.decorationByKey(item.key), same(item));
      }
    }
    expect(ReadlogCatalogs.decorationByKey('no-existe'), isNull);
  });
}
