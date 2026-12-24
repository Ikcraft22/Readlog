import 'dart:io';
import 'dart:typed_data';

import 'package:epub_pro/epub_pro.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Servicio de ebooks: guarda los EPUB en el almacenamiento privado de la
/// app (como las portadas) y los parsea con `epub_pro`.
class EbookService {
  EbookService({Directory? ebooksDirectory, EbookParser? parser})
    : _providedDirectory = ebooksDirectory,
      _parser = parser ?? EpubReader.readBook;

  final Directory? _providedDirectory;

  /// Parseo del EPUB; inyectable en pruebas.
  final EbookParser _parser;

  Future<Directory> _ebooksDir() async {
    if (_providedDirectory case final directory?) return directory;
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'ebooks'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Guarda los bytes del EPUB y devuelve la ruta local.
  Future<String> saveEpub(String bookId, Uint8List bytes) async {
    final dir = await _ebooksDir();
    final dest = File(p.join(dir.path, '$bookId.epub'));
    await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  /// Lee los bytes de un EPUB ya guardado.
  Future<Uint8List> loadEpub(String path) => File(path).readAsBytes();

  /// Borra el EPUB de un libro si existe.
  Future<void> deleteEpub(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  /// Parsea los bytes del EPUB: metadatos y capítulos.
  Future<EpubBook> parseEpub(Uint8List bytes) => _parser(bytes);

  /// Aplana el árbol de capítulos (spine + subcapítulos) en una lista
  /// ordenada de lectura, que es lo que navega el lector.
  static List<EpubChapter> flattenChapters(EpubBook book) {
    final result = <EpubChapter>[];
    void walk(List<EpubChapter> chapters) {
      for (final chapter in chapters) {
        result.add(chapter);
        walk(chapter.subChapters);
      }
    }

    walk(book.chapters);
    return result;
  }

  /// Número de capítulos de lectura del libro (lista aplanada).
  static int chapterCount(EpubBook book) => flattenChapters(book).length;
}

/// Firma del parseo de EPUB, inyectable en pruebas.
typedef EbookParser = Future<EpubBook> Function(List<int> bytes);
