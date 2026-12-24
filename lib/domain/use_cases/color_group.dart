import 'package:flutter/painting.dart';

import '../models/book.dart';

/// Familias de color para filtrar la biblioteca.
enum ColorGroup {
  red,
  orange,
  yellow,
  green,
  blue,
  purple,
  pink,
  light,
  dark,
  gray,
}

/// Temperatura general de un color.
enum ColorTone { warm, cold, neutral }

ColorGroup colorGroupOf(int color) {
  final hsl = HSLColor.fromColor(Color(color));
  if (hsl.lightness < 0.18) return ColorGroup.dark;
  if (hsl.lightness > 0.8) return ColorGroup.light;
  if (hsl.saturation < 0.18) return ColorGroup.gray;
  return switch (hsl.hue) {
    < 15 || >= 345 => ColorGroup.red,
    < 45 => ColorGroup.orange,
    < 70 => ColorGroup.yellow,
    < 170 => ColorGroup.green,
    < 255 => ColorGroup.blue,
    < 300 => ColorGroup.purple,
    _ => ColorGroup.pink,
  };
}

ColorTone colorToneOf(int color) {
  final hsl = HSLColor.fromColor(Color(color));
  if (hsl.saturation < 0.18 || hsl.lightness < 0.12 || hsl.lightness > 0.95) {
    return ColorTone.neutral;
  }
  return hsl.hue < 70 || hsl.hue >= 300 ? ColorTone.warm : ColorTone.cold;
}

/// Tono con más libros y promedio de páginas de los libros de ese tono.
({ColorTone tone, int? averagePages})? predominantTone(
  List<Book> books, {
  required int Function(Book) colorOf,
}) {
  if (books.isEmpty) return null;
  final byTone = <ColorTone, List<Book>>{};
  for (final book in books) {
    byTone.putIfAbsent(colorToneOf(colorOf(book)), () => []).add(book);
  }
  // En empate gana el primero: cálido, frío, neutro.
  final tone = ColorTone.values.reduce(
    (a, b) => (byTone[b]?.length ?? 0) > (byTone[a]?.length ?? 0) ? b : a,
  );
  final pages = [
    for (final book in byTone[tone]!)
      if ((book.pageCount ?? 0) > 0) book.pageCount!,
  ];
  return (
    tone: tone,
    averagePages: pages.isEmpty
        ? null
        : (pages.reduce((a, b) => a + b) / pages.length).round(),
  );
}
