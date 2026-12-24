import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Color dominante (ARGB) de una portada, decodificando sus píxeles.
///
/// Agrupa los píxeles opacos en cubos de 16 niveles por canal y devuelve el
/// promedio del cubo más poblado. `null` si la imagen no se puede leer.
int? dominantCoverColor(Uint8List bytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    return null;
  }
  if (decoded == null) return null;
  final image = decoded.width > 64
      ? img.copyResize(decoded, width: 64)
      : decoded;

  final buckets = <int, List<int>>{};
  for (final pixel in image) {
    final alpha = pixel.aNormalized;
    if (alpha < 0.5) continue;
    final r = (pixel.rNormalized * 255).round();
    final g = (pixel.gNormalized * 255).round();
    final b = (pixel.bNormalized * 255).round();
    final key = (r >> 4 << 8) | (g >> 4 << 4) | (b >> 4);
    final bucket = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
    bucket[0]++;
    bucket[1] += r;
    bucket[2] += g;
    bucket[3] += b;
  }
  if (buckets.isEmpty) return null;
  final top = buckets.values.reduce((a, b) => b[0] > a[0] ? b : a);
  int channel(int i) => math.min(255, (top[i] / top[0]).round());
  return 0xFF000000 | (channel(1) << 16) | (channel(2) << 8) | channel(3);
}
