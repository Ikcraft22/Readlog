import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Contraste mínimo para dejar el título en blanco.
const _minWhiteContrast = 3.0;

/// Contraste que se busca para el color complementario.
const _targetContrast = 4.5;

/// Relación de contraste WCAG entre dos colores opacos.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Color del texto sobre un lomo: blanco o, si se confunde con el fondo, el
/// complementario oscurecido hasta que se lea.
Color spineTextColor(Color background) {
  if (contrastRatio(Colors.white, background) >= _minWhiteContrast) {
    return Colors.white;
  }
  final hsl = HSLColor.fromColor(background);
  var complement = hsl.withHue((hsl.hue + 180) % 360);
  var color = complement.toColor();
  while (contrastRatio(color, background) < _targetContrast &&
      complement.lightness > 0) {
    complement = complement.withLightness(
      math.max(0, complement.lightness - 0.05),
    );
    color = complement.toColor();
  }
  return color;
}
