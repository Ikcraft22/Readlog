import 'dart:io';
import 'dart:ui';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Almacena portadas y lomos localmente en caché para funcionamiento 100% offline
/// y genera un color de acento determinista para lomos 3D y calendario.
class CoverStorageService {
  CoverStorageService({http.Client? client, Directory? coversDirectory})
    : _client = client ?? http.Client(),
      _providedCoversDirectory = coversDirectory;

  final http.Client _client;
  final Directory? _providedCoversDirectory;
  static const _uuid = Uuid();

  Future<Directory> _coversDir() async {
    if (_providedCoversDirectory case final directory?) {
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return directory;
    }
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'covers'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Borra todas las imágenes guardadas (portadas, lomos y foto de perfil).
  Future<void> deleteAllFiles() async {
    final dir = await _coversDir();
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Copia un archivo local (ej. portada elegida o lomo fotografiado) a almacenamiento persistente.
  Future<String?> persistLocalImage(
    String sourcePath,
    String bookId, {
    String suffix = 'cover',
  }) async {
    if (kIsWeb) return sourcePath;
    final src = File(sourcePath);
    if (!await src.exists()) return null;
    final dir = await _coversDir();
    final ext = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final dest = File(p.join(dir.path, '${bookId}_$suffix$ext'));
    await src.copy(dest.path);
    return dest.path;
  }

  Future<String> persistSpineImageBytes(Uint8List bytes, String bookId) async {
    if (bytes.isEmpty) {
      throw const FormatException('La imagen del lomo está vacía.');
    }
    final dir = await _coversDir();
    final dest = File(p.join(dir.path, '${bookId}_spine.jpg'));
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  Future<String> persistBackupImage(
    Uint8List bytes, {
    required String kind,
    required String extension,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'La restauración de imágenes no está disponible en Web.',
      );
    }
    if (kind != 'cover' && kind != 'spine') {
      throw ArgumentError.value(kind, 'kind', 'Tipo de imagen no válido.');
    }
    if (bytes.isEmpty) {
      throw const FormatException('La imagen de respaldo está vacía.');
    }

    final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
        ? extension.toLowerCase()
        : '.img';
    final dir = await _coversDir();
    final dest = File(p.join(dir.path, '${_uuid.v4()}_$kind$safeExtension'));
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  /// Guarda «Tu foto» (fondo de la app) y borra la anterior, si había.
  Future<String> persistBackgroundPhoto(
    Uint8List bytes, {
    required String extension,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'El fondo con foto no está disponible en Web.',
      );
    }
    if (bytes.isEmpty) {
      throw const FormatException('La foto está vacía.');
    }
    final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
        ? extension.toLowerCase()
        : '.img';
    final dir = await _coversDir();
    final previous = dir
        .listSync()
        .whereType<File>()
        .where((file) => p.basename(file.path).contains('_background.'))
        .toList();
    final dest = File(
      p.join(dir.path, '${_uuid.v4()}_background$safeExtension'),
    );
    await dest.writeAsBytes(bytes, flush: true);
    for (final file in previous) {
      try {
        await file.delete();
      } catch (_) {}
    }
    return dest.path;
  }

  Future<String> persistProfileAvatar(
    Uint8List bytes, {
    required String extension,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'El almacenamiento de fotos de perfil no está disponible en Web.',
      );
    }
    if (bytes.isEmpty) {
      throw const FormatException('La foto de perfil está vacía.');
    }

    final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
        ? extension.toLowerCase()
        : '.img';
    final dir = await _coversDir();
    final dest = File(p.join(dir.path, '${_uuid.v4()}_profile$safeExtension'));
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  /// Descarga y cachea una portada remota si aún no existe en disco.
  Future<String?> cacheNetworkCover(String url, String bookId) async {
    if (kIsWeb || url.trim().isEmpty) return null;
    try {
      final dir = await _coversDir();
      final hash = md5.convert(url.codeUnits).toString().substring(0, 8);
      final dest = File(p.join(dir.path, '${bookId}_$hash.jpg'));
      if (await dest.exists()) return dest.path;

      final resp = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
        await dest.writeAsBytes(resp.bodyBytes);
        return dest.path;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Genera un color elegante y estable a partir del título/autor o bytes de portada.
  static int deterministicSpineColor(String seedText) {
    const palette = [
      0xFF3A5A78,
      0xFF6B3E4E,
      0xFF2E5A44,
      0xFF7B4B2A,
      0xFF4A3F6B,
      0xFF2B4C59,
      0xFF8C4A32,
      0xFF3E4E50,
      0xFF5E4352,
      0xFF445D48,
    ];
    final hash = seedText.codeUnits.fold<int>(
      0,
      (acc, c) => (acc * 31 + c) & 0x7fffffff,
    );
    return palette[hash % palette.length];
  }

  /// Extrae un color dominante aproximado de bytes de imagen sin bloquear el hilo principal.
  static int extractApproximateColor(Uint8List bytes) {
    if (bytes.length < 32) return 0xFF4A5568;
    var r = 0;
    var g = 0;
    var b = 0;
    var count = 0;
    final step = (bytes.length / 64).floor().clamp(3, 4096);
    for (var i = 16; i + 2 < bytes.length; i += step) {
      r += bytes[i];
      g += bytes[i + 1];
      b += bytes[i + 2];
      count++;
    }
    if (count == 0) return 0xFF4A5568;
    final color = Color.fromARGB(
      255,
      (r ~/ count).clamp(40, 215),
      (g ~/ count).clamp(40, 215),
      (b ~/ count).clamp(40, 215),
    );
    return color.toARGB32();
  }
}
