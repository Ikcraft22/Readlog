import 'dart:typed_data';

import 'package:epub_pro/epub_pro.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/book.dart';
import '../repositories/readlog_repository.dart';
import 'ebook_service.dart';
import 'gutenberg_service.dart';
import 'pdf_service.dart';

/// Orquesta la llegada de ebooks a la biblioteca: descarga desde
/// Gutenberg, guarda el EPUB en almacenamiento privado, parsea sus
/// metadatos y da de alta (o amplía) el libro.
class EbookImportService {
  EbookImportService({
    required this.gutenberg,
    required this.ebooks,
    required this.repository,
    PdfService? pdfs,
    Uuid? uuid,
  }) : pdfs = pdfs ?? PdfService(),
       _uuid = uuid ?? const Uuid();

  final GutenbergService gutenberg;
  final EbookService ebooks;
  final PdfService pdfs;
  final ReadlogRepository repository;
  final Uuid _uuid;

  /// Descarga el EPUB de un resultado de Gutenberg, lo guarda y crea el
  /// libro en «Por leer» con formato ebook y capítulos contados.
  Future<Book> importFromGutenberg(
    GutenbergBookResult result, {
    String? shelfId,
  }) {
    return importDownloadedEpub(
      download: () => gutenberg.downloadEpub(result),
      title: result.title,
      authors: result.authors,
      coverUrl: result.coverUrl,
      languageCode: result.language,
      shelfId: shelfId,
    );
  }

  /// Descarga un EPUB a través de la función de la fuente elegida y crea
  /// el libro en «Por leer». Es el punto de entrada genérico para todas
  /// las fuentes del buscador de libros gratuitos.
  Future<Book> importDownloadedEpub({
    required Future<Uint8List> Function() download,
    required String title,
    List<String> authors = const [],
    String? coverUrl,
    String? languageCode,
    String? shelfId,
  }) async {
    final bytes = await download();
    final bookId = _uuid.v4();
    final epubPath = await ebooks.saveEpub(bookId, bytes);
    final parsed = await _safeParse(bytes);

    final targetShelf =
        shelfId ??
        (repository.shelfBySlug(ShelfSlug.toRead)?.id ??
            repository.shelves.first.id);

    final metadata = parsed?.schema?.package?.metadata;
    final book = Book(
      id: bookId,
      title: _nonEmpty(parsed?.title) ?? _nonEmpty(title) ?? 'EPUB',
      authors: _mergedAuthors(parsed, authors),
      publisher: _nonEmpty(_firstOrNull(metadata?.publishers)),
      languageCode:
          _nonEmpty(_firstOrNull(metadata?.languages)) ?? languageCode,
      description: _nonEmpty(metadata?.description),
      coverUrl: coverUrl,
      format: BookFormat.ebook,
      shelfId: targetShelf,
      ebookPath: epubPath,
      chaptersTotal: parsed == null ? null : EbookService.chapterCount(parsed),
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    return repository.upsertBook(book);
  }

  /// Descarga el EPUB de un resultado de Gutenberg y lo adjunta a un libro
  /// existente (flujo «Agregar Ebook» → Buscar en Gutenberg).
  Future<Book> attachFromGutenberg(Book book, GutenbergBookResult result) {
    return attachDownloaded(
      book,
      () => gutenberg.downloadEpub(result),
      coverUrl: result.coverUrl,
      languageCode: result.language,
    );
  }

  /// Descarga y adjunta el EPUB de cualquier fuente del buscador.
  Future<Book> attachDownloaded(
    Book book,
    Future<Uint8List> Function() download, {
    String? coverUrl,
    String? languageCode,
  }) async {
    final bytes = await download();
    return attachEpub(
      book,
      bytes,
      coverUrl: book.coverUrl == null || book.coverUrl!.isEmpty
          ? coverUrl
          : null,
      languageCode: book.languageCode == null || book.languageCode!.isEmpty
          ? languageCode
          : null,
    );
  }

  /// Importa un EPUB local como libro nuevo en «Por leer».
  ///
  /// A diferencia de Gutenberg, el archivo ya está en el dispositivo:
  /// se copian sus bytes al almacenamiento privado y se parsean sus
  /// metadatos (título, autores, idioma y capítulos).
  Future<Book> importEpub(
    Uint8List bytes, {
    String? title,
    List<String>? authors,
    String? languageCode,
    String? shelfId,
  }) async {
    final bookId = _uuid.v4();
    final epubPath = await ebooks.saveEpub(bookId, bytes);
    final parsed = await _safeParse(bytes);

    final targetShelf =
        shelfId ??
        (repository.shelfBySlug(ShelfSlug.toRead)?.id ??
            repository.shelves.first.id);

    final metadata = parsed?.schema?.package?.metadata;
    final book = Book(
      id: bookId,
      title:
          _nonEmpty(title) ??
          _nonEmpty(parsed?.title) ??
          _nonEmpty(metadata?.titles.firstOrNull) ??
          'EPUB',
      authors: _mergedAuthors(parsed, authors ?? const []),
      publisher: _nonEmpty(_firstOrNull(metadata?.publishers)),
      languageCode:
          _nonEmpty(languageCode) ??
          _nonEmpty(_firstOrNull(metadata?.languages)),
      description: _nonEmpty(metadata?.description),
      format: BookFormat.ebook,
      shelfId: targetShelf,
      ebookPath: epubPath,
      chaptersTotal: parsed == null ? null : EbookService.chapterCount(parsed),
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    return repository.upsertBook(book);
  }

  /// Importa un PDF local como libro nuevo en «Por leer».
  ///
  /// Los PDF no llevan metadatos fiables: el título lo aporta quien llama
  /// (normalmente el nombre del archivo) y las páginas alimentan el
  /// progreso (`pageCount`).
  Future<Book> importPdf(
    Uint8List bytes, {
    required String title,
    List<String> authors = const [],
    String? shelfId,
    int? pageCount,
  }) async {
    final bookId = _uuid.v4();
    final pdfPath = await pdfs.savePdf(bookId, bytes);

    final targetShelf =
        shelfId ??
        (repository.shelfBySlug(ShelfSlug.toRead)?.id ??
            repository.shelves.first.id);

    final book = Book(
      id: bookId,
      title: title,
      authors: authors,
      format: BookFormat.ebook,
      shelfId: targetShelf,
      pdfPath: pdfPath,
      pageCount: pageCount,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    return repository.upsertBook(book);
  }

  /// Adjunta un PDF ya descargado a un libro existente. Si el libro no
  /// tenía número de páginas, se usa el del PDF para el progreso.
  Future<Book> attachPdf(
    Book book,
    Uint8List bytes, {
    int? pageCount,
  }) async {
    final pdfPath = await pdfs.savePdf(book.id, bytes);
    final physical = switch (book.format) {
      BookFormat.hardcover ||
      BookFormat.paperback ||
      BookFormat.audiobook => true,
      _ => false,
    };
    return repository.upsertBook(
      book.copyWith(
        format: physical ? BookFormat.mixed : BookFormat.ebook,
        pdfPath: pdfPath,
        pageCount: book.pageCount ?? pageCount,
      ),
    );
  }

  /// Quita el PDF de un libro. Un libro mixto vuelve a ebook si conserva
  /// el EPUB, o a tapa blanda si se queda sin formato digital.
  Future<Book> detachPdf(Book book) async {
    final path = book.pdfPath;
    if (path != null) await pdfs.deletePdf(path);
    return repository.upsertBook(
      book.copyWith(
        clearPdfPath: true,
        format: book.format == BookFormat.mixed
            ? (book.ebookPath != null ? BookFormat.ebook : BookFormat.paperback)
            : book.format,
      ),
    );
  }

  /// Adjunta un EPUB ya descargado a un libro existente («Agregar Ebook»).
  /// Los libros físicos pasan a formato mixto; el resto a ebook.
  Future<Book> attachEpub(
    Book book,
    Uint8List bytes, {
    String? coverUrl,
    String? languageCode,
  }) async {
    final epubPath = await ebooks.saveEpub(book.id, bytes);
    final parsed = await _safeParse(bytes);

    final physical = switch (book.format) {
      BookFormat.hardcover ||
      BookFormat.paperback ||
      BookFormat.audiobook => true,
      _ => false,
    };

    return repository.upsertBook(
      book.copyWith(
        format: physical ? BookFormat.mixed : BookFormat.ebook,
        ebookPath: epubPath,
        coverUrl: coverUrl,
        languageCode: languageCode,
        chaptersTotal: parsed == null
            ? book.chaptersTotal
            : EbookService.chapterCount(parsed),
      ),
    );
  }

  /// Quita el EPUB de un libro y vuelve a formato físico si era mixto.
  /// Si queda un PDF, el libro pasa a ebook en lugar de físico.
  Future<Book> detachEpub(Book book) async {
    final path = book.ebookPath;
    if (path != null) await ebooks.deleteEpub(path);
    return repository.upsertBook(
      book.copyWith(
        clearEbookPath: true,
        clearEbookChapterIndex: true,
        clearEbookPositionCfi: true,
        clearEbookReaderPrefsJson: true,
        format: book.format == BookFormat.mixed
            ? (book.pdfPath != null ? BookFormat.ebook : BookFormat.paperback)
            : book.format,
      ),
    );
  }

  Future<EpubBook?> _safeParse(Uint8List bytes) async {
    try {
      return await ebooks.parseEpub(bytes);
    } on Object {
      // Un EPUB ilegible no impide guardar el archivo: el libro se crea
      // igual y el lector avisará al abrirlo.
      return null;
    }
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static List<String> _mergedAuthors(EpubBook? parsed, List<String> fallback) {
    final names = <String>[];
    final seen = <String>{};
    void add(String? name) {
      final trimmed = name?.trim() ?? '';
      if (trimmed.isEmpty) return;
      // Los EPUB repiten al autor como «Nombre, Apellido» (file-as): se
      // deduplica por tokens para no mostrar a la misma persona dos veces.
      final key = _authorKey(trimmed);
      if (seen.add(key)) names.add(trimmed);
    }

    if (parsed != null) {
      for (final author in parsed.authors) {
        add(author);
      }
      if (names.isEmpty) add(parsed.author);
    }
    for (final author in fallback) {
      add(author);
    }
    return names;
  }

  static String _authorKey(String name) {
    final tokens =
        name
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-záéíóúñü ]'), ' ')
            .split(RegExp(r'\s+'))
            .where((token) => token.isNotEmpty)
            .toList()
          ..sort();
    return tokens.join(' ');
  }

  static String? _firstOrNull(List<String>? values) {
    if (values == null || values.isEmpty) return null;
    return values.first;
  }
}
