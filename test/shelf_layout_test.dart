import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/ui/core/widgets/shelf_layout.dart';

ShelfDecoration deco(String id, double position, {String key = 'unknown'}) =>
    ShelfDecoration(
      id: id,
      shelfId: 's',
      category: 'x',
      itemKey: key,
      positionFraction: position,
      updatedAt: DateTime.utc(2026),
    );

List<ShelfEntry> order(int books, List<ShelfDecoration> decos) =>
    orderShelfEntries(
      books: [
        for (var i = 0; i < books; i++) (id: 'b$i', width: 80.0),
      ],
      decorations: decos,
      decorationWidth: (_) => 40,
    );

List<String> ids(List<ShelfEntry> entries) => [for (final e in entries) e.id];

void main() {
  group('orden', () {
    test('las posiciones antiguas quedan después de los libros, en orden', () {
      final entries = order(2, [deco('a', 0.9), deco('b', 0.2)]);
      expect(ids(entries), ['b0', 'b1', 'b', 'a']);
    });

    test('insertar en un hueco coloca la decoración entre dos libros', () {
      final base = order(3, const []);
      final position = positionForInsert(base, 1);
      expect(position, 1001.5);
      final entries = order(3, [deco('d', position)]);
      expect(ids(entries), ['b0', 'd', 'b1', 'b2']);
    });

    test('insertar al principio y al final', () {
      final base = order(2, const []);
      expect(positionForInsert(base, 0), 1000.5);
      expect(positionForInsert(base, 2), 1002.5);
      expect(ids(order(2, [deco('d', 1000.5)])), ['d', 'b0', 'b1']);
      expect(ids(order(2, [deco('d', 1002.5)])), ['b0', 'b1', 'd']);
    });

    test('mover a otro hueco y detectar que no hay cambio', () {
      final entries = order(3, [deco('d', 1001.5)]); // b0 d b1 b2
      expect(positionForMove(entries, 'd', 1), isNull);
      expect(positionForMove(entries, 'd', 2), isNull);
      expect(positionForMove(entries, 'd', 3), 1002.5); // entre b1 y b2
      expect(positionForMove(entries, 'd', 4), 1003.5); // al final
      expect(positionForMove(entries, 'd', 0), 1000.5); // al principio
    });
  });

  group('filas', () {
    test('sin objetos no hay filas', () {
      expect(
        layoutShelfRows(entries: const [], maxWidth: 300, bookGap: 6),
        isEmpty,
      );
    });

    test('un objeto que pasa del final de la tabla empieza otra fila', () {
      final entries = order(5, const []);
      final rows = layoutShelfRows(entries: entries, maxWidth: 250, bookGap: 6);
      expect([for (final r in rows) r.length], [2, 2, 1]);
      expect(rows[0][0].left, 4);
      expect(rows[0][1].left, 90);
      expect(rows[1][0].left, 4);
      expect(rows[1][0].entryIndex, 2);
      expect(rows.every((r) => r.isNotEmpty), isTrue);
    });

    test('un solo objeto más ancho que la tabla no genera filas vacías', () {
      final rows = layoutShelfRows(
        entries: order(1, const []),
        maxWidth: 50,
        bookGap: 6,
      );
      expect(rows.length, 1);
      expect(rows.single.length, 1);
    });

    test('entre una decoración y su vecino hay el margen fijo', () {
      final entries = order(1, [deco('d', 1001.5)]); // b0 d
      final rows = layoutShelfRows(entries: entries, maxWidth: 400, bookGap: 6);
      expect(rows.single[1].left, 4 + 80 + kShelfObjectGap);
    });
  });

  group('botones +', () {
    test('uno por hueco: dos libros juntos comparten un solo +', () {
      final entries = order(3, const []);
      final rows = layoutShelfRows(entries: entries, maxWidth: 400, bookGap: 6);
      final markers = shelfGapMarkers(
        rows,
        maxWidth: 400,
        entryCount: entries.length,
      );
      expect([for (final m in markers) m.gapIndex], [0, 1, 2, 3]);
      // Entre el primer y el segundo libro: punto medio del hueco.
      expect(markers[1].center, (84 + 90) / 2);
    });

    test('con varias filas cada hueco sigue teniendo un solo +', () {
      final entries = order(5, const []);
      final rows = layoutShelfRows(entries: entries, maxWidth: 250, bookGap: 6);
      final markers = shelfGapMarkers(
        rows,
        maxWidth: 250,
        entryCount: entries.length,
      );
      expect([for (final m in markers) m.gapIndex], [0, 1, 2, 3, 4, 5]);
      expect(markers.last.row, 2);
    });
  });

  test('el tamaño de una decoración sigue la proporción del dibujo', () {
    final croissant = shelfDecorationBox('food_croissant', 1, 174);
    expect(croissant.width, kDecorationBaseSize);
    expect(croissant.height, closeTo(kDecorationBaseSize / 1.508, 0.01));
    final unknown = shelfDecorationBox('unknown', 1, 174);
    expect(unknown.width, unknown.height);
  });
}
