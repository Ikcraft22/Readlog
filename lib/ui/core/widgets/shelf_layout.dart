import 'dart:math' as math;

import '../../../core/constants/catalogs.dart';
import '../../../domain/models/shelf.dart';

/// Separación visible entre una decoración y su vecino (libro u objeto).
const double kShelfObjectGap = 10;

/// Margen de la fila de objetos respecto a los bordes de la tabla.
const double kShelfSidePadding = 4;

/// Lado de la caja de una decoración a escala 1.
const double kDecorationBaseSize = 56;

/// Las posiciones guardadas con este desplazamiento (o más de la mitad) son
/// "ordinales": `positionFraction = kShelfOrderOffset + coordenada`, donde el
/// libro número `i` (desde 0) vale `i + 1`. Así una decoración queda entre dos
/// libros sin cambiar el esquema de la base de datos.
///
/// Las posiciones antiguas (fracción de 0 a 1 del ancho) se tratan como
/// "después del último libro", en el orden en que estaban.
const double kShelfOrderOffset = 1000;

/// Lado mayor de una decoración con la [scale] dada.
double decorationSide(double scale, double maxHeight) =>
    (kDecorationBaseSize * scale)
        .clamp(30.0, math.max(30.0, math.min(104.0, maxHeight - 14)))
        .toDouble();

/// Tamaño visible de una decoración: el lado mayor mide [decorationSide] y el
/// otro sigue la proporción del PNG recortado, para que apoye en la tabla.
({double width, double height}) shelfDecorationBox(
  String itemKey,
  double scale,
  double maxHeight,
) {
  final side = decorationSide(scale, maxHeight);
  final aspect = ReadlogCatalogs.decorationByKey(itemKey)?.aspect ?? 1.0;
  return aspect >= 1
      ? (width: side, height: side / aspect)
      : (width: side * aspect, height: side);
}

/// Un libro o una decoración, en el orden en que se ven sobre el estante.
class ShelfEntry {
  ShelfEntry({
    required this.id,
    required this.width,
    required this.coord,
    this.decoration,
  });

  final String id;
  final double width;

  /// Posición en la línea ordenada: los libros valen 1, 2, 3...
  final double coord;

  /// Solo si es una decoración.
  final ShelfDecoration? decoration;

  bool get isDecoration => decoration != null;
}

/// Coordenada de una decoración en la línea ordenada del estante.
double decorationCoord(ShelfDecoration deco, int bookCount) {
  final p = deco.positionFraction;
  if (p >= kShelfOrderOffset / 2) return p - kShelfOrderOffset;
  final fraction = p.clamp(0.0, 1.0).toDouble();
  return bookCount + 0.5 + fraction * 0.4;
}

/// Une libros y decoraciones en una sola lista ordenada. Los libros mantienen
/// el orden recibido.
List<ShelfEntry> orderShelfEntries({
  required List<({String id, double width})> books,
  required List<ShelfDecoration> decorations,
  required double Function(ShelfDecoration deco) decorationWidth,
}) {
  final entries = <ShelfEntry>[
    for (var i = 0; i < books.length; i++)
      ShelfEntry(id: books[i].id, width: books[i].width, coord: i + 1.0),
    for (final d in decorations)
      ShelfEntry(
        id: d.id,
        width: decorationWidth(d),
        coord: decorationCoord(d, books.length),
        decoration: d,
      ),
  ];
  entries.sort((a, b) {
    final byCoord = a.coord.compareTo(b.coord);
    if (byCoord != 0) return byCoord;
    if (a.isDecoration != b.isDecoration) return a.isDecoration ? 1 : -1;
    return a.id.compareTo(b.id);
  });
  return entries;
}

/// Un objeto colocado en una fila de la tabla.
class ShelfPlacement {
  ShelfPlacement(this.entry, this.left, this.entryIndex);

  final ShelfEntry entry;
  final double left;

  /// Posición del objeto en la lista completa de objetos del estante.
  final int entryIndex;

  double get right => left + entry.width;
}

/// Reparte los objetos en filas: cuando uno no cabe antes del final de la
/// tabla, empieza una fila nueva (otra tabla). Nunca devuelve filas vacías.
List<List<ShelfPlacement>> layoutShelfRows({
  required List<ShelfEntry> entries,
  required double maxWidth,
  required double bookGap,
  double objectGap = kShelfObjectGap,
  double sidePadding = kShelfSidePadding,
}) {
  final rows = <List<ShelfPlacement>>[];
  var row = <ShelfPlacement>[];
  var cursor = sidePadding;
  ShelfEntry? previous;
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final before = previous;
    final gap = (before == null || row.isEmpty)
        ? 0.0
        : (before.isDecoration || entry.isDecoration ? objectGap : bookGap);
    final start = row.isEmpty ? sidePadding : cursor + gap;
    final overflows = start + entry.width > maxWidth - sidePadding;
    if (row.isNotEmpty && overflows) {
      rows.add(row);
      row = <ShelfPlacement>[ShelfPlacement(entry, sidePadding, i)];
      cursor = sidePadding + entry.width;
    } else {
      row.add(ShelfPlacement(entry, start, i));
      cursor = start + entry.width;
    }
    previous = entry;
  }
  if (row.isNotEmpty) rows.add(row);
  return rows;
}

/// Botón "+" entre dos objetos (o en un extremo).
class ShelfGapMarker {
  const ShelfGapMarker({
    required this.gapIndex,
    required this.row,
    required this.center,
  });

  /// Índice donde se insertaría el objeto nuevo en la lista de objetos.
  final int gapIndex;
  final int row;

  /// Centro horizontal del botón dentro de la fila.
  final double center;
}

/// Un solo "+" por hueco: al principio de cada fila, entre objetos contiguos
/// (dos libros juntos comparten un único "+") y al final de la última fila.
List<ShelfGapMarker> shelfGapMarkers(
  List<List<ShelfPlacement>> rows, {
  required double maxWidth,
  required int entryCount,
  double halfSize = 11,
}) {
  final markers = <ShelfGapMarker>[];
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    for (var j = 0; j < row.length; j++) {
      final item = row[j];
      final center = j == 0
          ? kShelfSidePadding + halfSize
          : (row[j - 1].right + item.left) / 2;
      markers.add(
        ShelfGapMarker(gapIndex: item.entryIndex, row: r, center: center),
      );
    }
  }
  if (rows.isNotEmpty) {
    final last = rows.last.last;
    final center = math.min(
      maxWidth - kShelfSidePadding - halfSize,
      last.right + kShelfSidePadding + halfSize,
    );
    markers.add(
      ShelfGapMarker(
        gapIndex: entryCount,
        row: rows.length - 1,
        center: center,
      ),
    );
  }
  return markers;
}

/// Coordenada para insertar un objeto nuevo en el hueco [gap] (0 = antes del
/// primero, `entries.length` = después del último).
double coordForInsert(List<ShelfEntry> entries, int gap) {
  if (entries.isEmpty) return 0.5;
  if (gap <= 0) return entries.first.coord - 0.5;
  if (gap >= entries.length) return entries.last.coord + 0.5;
  return (entries[gap - 1].coord + entries[gap].coord) / 2;
}

/// Valor de `positionFraction` para insertar en el hueco [gap].
double positionForInsert(List<ShelfEntry> entries, int gap) =>
    kShelfOrderOffset + coordForInsert(entries, gap);

/// Valor de `positionFraction` al mover la decoración [movedId] al hueco [gap]
/// (índice en la lista completa). Devuelve null si ya está en ese sitio.
double? positionForMove(List<ShelfEntry> entries, String movedId, int gap) {
  final from = entries.indexWhere((e) => e.id == movedId);
  if (from < 0 || gap == from || gap == from + 1) return null;
  final without = [...entries]..removeAt(from);
  final target = gap > from ? gap - 1 : gap;
  return positionForInsert(without, target);
}
