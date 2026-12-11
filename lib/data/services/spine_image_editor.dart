import 'dart:typed_data';

import 'package:image/image.dart' as img;

class SpineImageEditor {
  static Uint8List process({
    required Uint8List sourceBytes,
    required int quarterTurns,
    required double cropInset,
    required double brightness,
    required double saturation,
  }) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) {
      throw const FormatException('El archivo no contiene una imagen válida.');
    }

    var edited = decoded;
    final turns = quarterTurns % 4;
    if (turns != 0) {
      edited = img.copyRotate(edited, angle: turns * 90);
    }

    final inset = cropInset.clamp(0, 0.45);
    final x = (edited.width * inset).round().clamp(0, (edited.width - 1) ~/ 2);
    final y = (edited.height * inset).round().clamp(
      0,
      (edited.height - 1) ~/ 2,
    );
    if (x != 0 || y != 0) {
      edited = img.copyCrop(
        edited,
        x: x,
        y: y,
        width: edited.width - x * 2,
        height: edited.height - y * 2,
      );
    }

    edited = img.adjustColor(
      edited,
      brightness: brightness.clamp(0.5, 1.5),
      saturation: saturation.clamp(0, 2),
    );
    return Uint8List.fromList(img.encodeJpg(edited, quality: 92));
  }

  static int averageColor(Uint8List encodedBytes) {
    final image = img.decodeImage(encodedBytes);
    if (image == null) {
      throw const FormatException('El archivo no contiene una imagen válida.');
    }

    var red = 0;
    var green = 0;
    var blue = 0;
    var samples = 0;
    final xStep = (image.width ~/ 24).clamp(1, image.width);
    final yStep = (image.height ~/ 24).clamp(1, image.height);
    for (var y = 0; y < image.height; y += yStep) {
      for (var x = 0; x < image.width; x += xStep) {
        final pixel = image.getPixel(x, y);
        red += pixel.r.toInt();
        green += pixel.g.toInt();
        blue += pixel.b.toInt();
        samples++;
      }
    }
    return 0xFF000000 |
        ((red ~/ samples) << 16) |
        ((green ~/ samples) << 8) |
        (blue ~/ samples);
  }
}

Uint8List processSpineImageMessage(Map<String, Object?> request) {
  final sourceBytes = request['sourceBytes'];
  final quarterTurns = request['quarterTurns'];
  final cropInset = request['cropInset'];
  final brightness = request['brightness'];
  final saturation = request['saturation'];
  if (sourceBytes is! Uint8List ||
      quarterTurns is! int ||
      cropInset is! num ||
      brightness is! num ||
      saturation is! num) {
    throw const FormatException('Los ajustes de imagen no son válidos.');
  }

  return SpineImageEditor.process(
    sourceBytes: sourceBytes,
    quarterTurns: quarterTurns,
    cropInset: cropInset.toDouble(),
    brightness: brightness.toDouble(),
    saturation: saturation.toDouble(),
  );
}
