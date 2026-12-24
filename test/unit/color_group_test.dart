import 'package:flutter_test/flutter_test.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/color_group.dart';

Book _book(String id, int color, int pages) => Book(
  id: id,
  title: id,
  shelfId: 'shelf',
  spineColorHex: color,
  pageCount: pages,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  test('clasifica los colores en familias', () {
    expect(colorGroupOf(0xFF2A5BD7), ColorGroup.blue);
    expect(colorGroupOf(0xFFFFF4E0), ColorGroup.light);
    expect(colorGroupOf(0xFF0A0A0A), ColorGroup.dark);
    expect(colorGroupOf(0xFF808080), ColorGroup.gray);
    expect(colorGroupOf(0xFFC81E28), ColorGroup.red);
  });

  test('calcula el tono predominante y su promedio de páginas', () {
    final stats = predominantTone([
      _book('a', 0xFFC81E28, 100),
      _book('b', 0xFFE8833A, 300),
      _book('c', 0xFF2A5BD7, 900),
    ], colorOf: (book) => book.spineColorHex!);

    expect(stats!.tone, ColorTone.warm);
    expect(stats.averagePages, 200);
  });
}
