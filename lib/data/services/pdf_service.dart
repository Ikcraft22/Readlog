import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

/// Servicio de PDFs: guarda los archivos en el almacenamiento privado de la
/// app (como los EPUB) y consulta sus datos básicos con `pdfrx`/pdfium.
class PdfService {
  PdfService({Directory? documentsDirectory, PdfPageCounter? pageCounter})
    : _providedDirectory = documentsDirectory,
      _pageCounter = pageCounter;

  final Directory? _providedDirectory;

  /// Cuenta las páginas del PDF; inyectable en pruebas.
  final PdfPageCounter? _pageCounter;

  Future<Directory> _documentsDir() async {
    if (_providedDirectory case final directory?) return directory;
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'documents'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Guarda los bytes del PDF y devuelve la ruta local.
  Future<String> savePdf(String bookId, Uint8List bytes) async {
    final dir = await _documentsDir();
    final dest = File(p.join(dir.path, '$bookId.pdf'));
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  /// Lee los bytes de un PDF ya guardado.
  Future<Uint8List> loadPdf(String path) => File(path).readAsBytes();

  /// Borra el PDF de un libro si existe.
  Future<void> deletePdf(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  /// Número de páginas del PDF. Lanza [FormatException] si no es un PDF
  /// válido o está dañado.
  Future<int> pageCount(Uint8List bytes) async {
    if (_pageCounter case final counter?) return counter(bytes);
    final document = await PdfDocument.openData(
      bytes,
      sourceName: 'memory:import.pdf',
    );
    try {
      return document.pages.length;
    } finally {
      await document.dispose();
    }
  }
}

/// Firma de conteo de páginas, inyectable en pruebas.
typedef PdfPageCounter = Future<int> Function(List<int> bytes);
