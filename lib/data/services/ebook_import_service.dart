import 'dart:typed_data';

import 'package:epub_pro/epub_pro.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/book.dart';
import '../repositories/readlog_repository.dart';
import 'ebook_service.dart';
import 'gutenberg_service.dart';

/// Orquesta la llegada de ebooks a la biblioteca: descarga desde
/// Gutenberg, guarda el EPUB en almacenamiento privado, parsea sus
/// metadatos y da de alta (o amplía) el libro.
class EbookImportService {
  EbookImportService({
    required this.gutenberg,
    required this.ebooks,
    required this.repository,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final GutenbergService gutenberg;
  final EbookService ebooks;
  final ReadlogRepository repository;
  final Uuid _uuid;

  /// Descarga el EPUB de un resultado de Gutenberg, lo guarda y crea el
  /// libro en «Por leer» con formato ebook y capítulos contados.
  Future<Book> importFromGutenberg(
    GutenbergBookResult result, {
    String? shelfId,
  }) async {
    final bytes = await gutenberg.downloadEpub(result);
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
      title: _nonEmpty(parsed?.title) ?? result.title,
      authors: _mergedAuthors(parsed, result.authors),
      publisher: _nonEmpty(_firstOrNull(metadata?.publishers)),
      languageCode:
          _nonEmpty(_firstOrNull(metadata?.languages)) ?? result.language,
      description: _nonEmpty(metadata?.description),
      coverUrl: result.coverUrl,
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
    return gutenberg
        .downloadEpub(result)
        .then(
          (bytes) => attachEpub(
            book,
            bytes,
            coverUrl: book.coverUrl == null || book.coverUrl!.isEmpty
                ? result.coverUrl
                : null,
            languageCode:
                book.languageCode == null || book.languageCode!.isEmpty
                ? result.language
                : null,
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
            ? BookFormat.paperback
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
