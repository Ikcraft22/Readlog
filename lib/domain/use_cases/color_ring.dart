import 'dart:math' as math;

import '../models/book.dart';

/// Porción del anillo «Tu biblioteca en color». Ángulos en radianes.
class ColorRingSlice {
  const ColorRingSlice({
    required this.bookId,
    required this.color,
    required this.start,
    required this.sweep,
  });

  final String bookId;
  final int color;
  final double start;
  final double sweep;
}

const _defaultPages = 300;

/// Una porción por libro, proporcional a sus páginas y ordenada por tono.
/// Un libro sin páginas cuenta como el promedio de los que sí las tienen.
List<ColorRingSlice> colorRingSlices(
  List<Book> books, {
  required int Function(Book) colorOf,
}) {
  if (books.isEmpty) return const [];
  final known = [
    for (final book in books)
      if ((book.pageCount ?? 0) > 0) book.pageCount!,
  ];
  final fallback = known.isEmpty
      ? _defaultPages.toDouble()
      : known.reduce((a, b) => a + b) / known.length;
  double weight(Book book) =>
      (book.pageCount ?? 0) > 0 ? book.pageCount!.toDouble() : fallback;

  final sorted = List<Book>.of(books)
    ..sort((a, b) {
      final byHue = _hue(colorOf(a)).compareTo(_hue(colorOf(b)));
      return byHue != 0 ? byHue : a.id.compareTo(b.id);
    });
  final total = sorted.fold<double>(0, (sum, book) => sum + weight(book));
  var start = -math.pi / 2;
  return [
    for (final book in sorted)
      ColorRingSlice(
        bookId: book.id,
        color: colorOf(book),
        start: start,
        sweep: _advance(
          weight(book) / total * 2 * math.pi,
          (sweep) => start += sweep,
        ),
      ),
  ];
}

/// Porción que cubre [angle] (radianes, como los de `atan2`).
ColorRingSlice? colorRingSliceAt(List<ColorRingSlice> slices, double angle) {
  if (slices.isEmpty) return null;
  final turn = (angle - slices.first.start) % (2 * math.pi);
  for (final slice in slices) {
    if (turn < slice.start - slices.first.start + slice.sweep) return slice;
  }
  return slices.last;
}

double _advance(double sweep, void Function(double) move) {
  move(sweep);
  return sweep;
}

double _hue(int color) {
  final r = (color >> 16) & 0xFF;
  final g = (color >> 8) & 0xFF;
  final b = color & 0xFF;
  final high = math.max(r, math.max(g, b));
  final delta = high - math.min(r, math.min(g, b));
  if (delta == 0) return 360;
  final double hue;
  if (high == r) {
    hue = ((g - b) / delta) % 6;
  } else if (high == g) {
    hue = (b - r) / delta + 2;
  } else {
    hue = (r - g) / delta + 4;
  }
  return hue * 60;
}
