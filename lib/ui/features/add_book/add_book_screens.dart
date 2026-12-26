import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/book_search_service.dart';
import '../../../data/services/ebook_import_service.dart';
import '../../../data/services/ebook_service.dart';
import '../../../data/services/gutenberg_service.dart';
import '../../../domain/models/book.dart';
import '../../../domain/use_cases/isbn_utils.dart';
import '../../../l10n/context_localizations.dart';

Future<void> showAddBookOptionsSheet(
  BuildContext context,
  ReadlogRepository repository,
) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ctx.l10n.addBook, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.qr_code_scanner)),
                title: Text(ctx.l10n.scanBarcode),
                subtitle: Text(ctx.l10n.isbnCameraOrScanner),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/add-book/scanner');
                },
              ),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.search_rounded)),
                title: Text(ctx.l10n.searchOnline),
                subtitle: Text(ctx.l10n.searchTitleAuthorIsbnFilters),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/add-book/online');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.edit_note_rounded),
                ),
                title: Text(ctx.l10n.addManually),
                subtitle: Text(ctx.l10n.manualBookSubtitle),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/add-book/manual');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.upload_file_outlined),
                ),
                title: Text(ctx.l10n.ebookImportFile),
                subtitle: Text(ctx.l10n.ebookImportFileSubtitle),
                onTap: () {
                  Navigator.pop(ctx);
                  _importDocumentFile(context, repository);
                },
              ),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.auto_awesome)),
                title: Text(ctx.l10n.recommendations),
                subtitle: Text(ctx.l10n.recommendationsSubtitle),
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/explore');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.menu_book_outlined),
                ),
                title: Text(ctx.l10n.freeLibrariesTitle),
                subtitle: Text(ctx.l10n.freeLibrariesOptionSubtitle),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/add-book/gutenberg');
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Importa un archivo EPUB o PDF local como libro nuevo en «Por leer».
Future<void> _importDocumentFile(
  BuildContext context,
  ReadlogRepository repository,
) async {
  final l10n = context.l10n;
  final files = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['epub', 'pdf'],
  );
  if (files.isEmpty || !context.mounted) return;
  final path = files.single.path;
  if (path == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.cannotAccessSelectedFile)),
    );
    return;
  }
  final isPdf = path.toLowerCase().endsWith('.pdf');
  final fileName = path.split(RegExp(r'[\\/]')).last;
  final fallbackTitle = fileName.replaceFirst(
    RegExp(r'\.(epub|pdf)$', caseSensitive: false),
    '',
  );

  final Uint8List bytes;
  try {
    bytes = await File(path).readAsBytes();
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.ebookImportFileError)),
      );
    }
    return;
  }
  if (!context.mounted) return;

  final importer = EbookImportService(
    gutenberg: GutenbergService(),
    ebooks: EbookService(),
    repository: repository,
  );

  // Validación temprana: un archivo ilegible no se importa.
  int? pdfPages;
  String? epubTitle;
  List<String>? epubAuthors;
  try {
    if (isPdf) {
      pdfPages = await importer.pdfs.pageCount(bytes);
    } else {
      final parsed = await EbookService().parseEpub(bytes);
      epubTitle = parsed.title;
      epubAuthors = parsed.authors.whereType<String>().toList();
    }
  } on Object {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isPdf ? l10n.ebookInvalidPdf : l10n.ebookInvalidEpub),
      ),
    );
    return;
  }
  if (!context.mounted) return;

  try {
    final book = isPdf
        ? await importer.importPdf(
            bytes,
            title: fallbackTitle.isEmpty ? fileName : fallbackTitle,
            pageCount: pdfPages,
          )
        : await importer.importEpub(
            bytes,
            title: (epubTitle?.trim().isEmpty ?? true)
                ? fallbackTitle
                : epubTitle!.trim(),
            authors: epubAuthors,
          );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.documentAddedToReading(book.title))),
    );
  } on Object {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.ebookImportFileError)),
    );
  }
}

// ============================================================================
// 1. Escáner de código de barras (ISBN) con Modo Masivo + Fallback PC
// ============================================================================

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({
    super.key,
    required this.repository,
    required this.searchService,
  });

  final ReadlogRepository repository;
  final BookSearchService searchService;

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final _isbnCtrl = TextEditingController();
  final _isbnFocus = FocusNode();
  final MobileScannerController? _scannerCtrl =
      (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
      ? MobileScannerController()
      : null;

  bool _bulkMode = false;
  bool _flashOn = false;
  bool _loading = false;
  String? _notFoundIsbn;
  final List<OnlineBookResult> _bulkQueue = [];
  final Set<String> _scannedIsbns = {};

  @override
  void dispose() {
    _isbnCtrl.dispose();
    _isbnFocus.dispose();
    _scannerCtrl?.dispose();
    super.dispose();
  }

  /// Envío desde el campo de texto: lo usa también un lector USB, que escribe
  /// los dígitos como si fuera un teclado y termina con Enter.
  Future<void> _submitTyped(String rawIsbn) async {
    if (_loading) return;
    final clean = IsbnUtils.normalize(rawIsbn);
    if (clean.isEmpty) return;
    _isbnCtrl.clear();
    await _handleIsbn(clean, typed: true);
    // Deja el campo listo para el siguiente código (lector USB o teclado).
    if (mounted) _isbnFocus.requestFocus();
  }

  Future<void> _handleIsbn(String rawIsbn, {bool typed = false}) async {
    final clean = IsbnUtils.normalize(rawIsbn);
    if (_loading) return;
    if (!IsbnUtils.isValid(clean)) {
      // La cámara ve muchos códigos que no son libros: se ignoran en silencio.
      // Si el código se escribió o llegó de un lector USB, se avisa.
      if (typed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.isbnInvalid(clean))),
        );
      }
      return;
    }
    if (_bulkMode && _scannedIsbns.contains(clean)) return;

    setState(() {
      _loading = true;
      _notFoundIsbn = null;
    });

    OnlineBookResult? result;
    try {
      result = await widget.searchService.lookupByIsbn(
        clean,
        googleApiKey: widget.repository.settings.googleBooksApiKey,
      );
    } on CatalogRateLimitException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.userMessage)));
      return;
    }

    if (!mounted) return;
    setState(() => _loading = false);

    final found = result;
    if (found == null) {
      setState(() => _notFoundIsbn = clean);
      return;
    }

    if (_bulkMode) {
      setState(() {
        _scannedIsbns.add(clean);
        _bulkQueue.add(found);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.addedToBulkQueue(found.title))),
      );
    } else {
      await _confirmAndSaveSingle(found);
    }
  }

  Future<void> _confirmAndSaveSingle(OnlineBookResult result) async {
    final repo = widget.repository;
    final defaultShelf =
        repo.shelfBySlug(ShelfSlug.toRead) ?? repo.shelves.first;
    var chosenShelfId = defaultShelf.id;

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(result.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(result.primaryAuthor),
              if (result.pageCount != null)
                Text(ctx.l10n.pageCount(result.pageCount!)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: chosenShelfId,
                decoration: InputDecoration(labelText: ctx.l10n.shelf),
                items: [
                  for (final s in repo.shelves)
                    DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => chosenShelfId = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.addToLibrary),
            ),
          ],
        ),
      ),
    );

    if (save == true) {
      await repo.upsertBook(
        result.toBook(id: const Uuid().v4(), shelfId: chosenShelfId),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.bookAddedToLibrary(result.title)),
          ),
        );
        context.pop();
      }
    }
  }

  Future<void> _saveBulkQueue() async {
    final repo = widget.repository;
    final shelf = repo.shelfBySlug(ShelfSlug.toRead) ?? repo.shelves.first;
    for (final item in _bulkQueue) {
      await repo.upsertBook(
        item.toBook(id: const Uuid().v4(), shelfId: shelf.id),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.booksAdded(_bulkQueue.length))),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final hasCamera = _scannerCtrl != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.scanIsbn),
        actions: [
          if (hasCamera)
            IconButton(
              tooltip: context.l10n.flashlight,
              icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
              onPressed: () {
                _scannerCtrl.toggleTorch();
                setState(() => _flashOn = !_flashOn);
              },
            ),
          FilterChip(
            label: Text(context.l10n.bulkMode),
            selected: _bulkMode,
            onSelected: (v) => setState(() => _bulkMode = v),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (hasCamera)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 280,
                child: MobileScanner(
                  controller: _scannerCtrl,
                  onDetect: (capture) {
                    for (final barcode in capture.barcodes) {
                      final raw = barcode.rawValue;
                      if (raw != null && raw.isNotEmpty) {
                        _handleIsbn(raw);
                        break;
                      }
                    }
                  },
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.qr_code_2_rounded,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.desktopScannerTitle,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.desktopScannerDescription,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _isbnCtrl,
                  focusNode: _isbnFocus,
                  autofocus: !hasCamera,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.isbnCodeDigits,
                    hintText: context.l10n.isbnExample,
                  ),
                  onSubmitted: _submitTyped,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _loading ? null : () => _submitTyped(_isbnCtrl.text),
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.search),
              ),
            ],
          ),
          if (_notFoundIsbn != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.errorContainer
                  .withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.isbnNotFound(_notFoundIsbn!),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(context.l10n.noIsbnMatch),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => _handleIsbn(_notFoundIsbn!),
                          child: Text(context.l10n.retry),
                        ),
                        FilledButton.icon(
                          onPressed: () =>
                              context.push('/add-book/online?q=$_notFoundIsbn'),
                          icon: const Icon(Icons.search_rounded),
                          label: Text(context.l10n.searchOnline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_bulkMode && _bulkQueue.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.scannedBooksCount(_bulkQueue.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                FilledButton.icon(
                  onPressed: _saveBulkQueue,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(context.l10n.saveAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in _bulkQueue)
              ListTile(
                dense: true,
                title: Text(item.title),
                subtitle: Text(item.primaryAuthor),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _bulkQueue.remove(item)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// 2. Buscar en Línea (Google Books + Open Library + Orden + Filtros)
// ============================================================================

class OnlineBookSearchScreen extends StatefulWidget {
  const OnlineBookSearchScreen({
    super.key,
    required this.repository,
    required this.searchService,
    this.initialQuery = '',
  });

  final ReadlogRepository repository;
  final BookSearchService searchService;
  final String initialQuery;

  @override
  State<OnlineBookSearchScreen> createState() => _OnlineBookSearchScreenState();
}

class _OnlineBookSearchScreenState extends State<OnlineBookSearchScreen> {
  late final TextEditingController _queryCtrl;
  OnlineSearchSort _sort = OnlineSearchSort.relevance;
  String? _languageFilter;
  RangeValues _yearRange = const RangeValues(1900, 2030);
  String? _genreFilter;
  String? _advAuthor;
  String? _advTitle;
  String? _advIsbn;

  bool _loading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  List<OnlineBookResult> _results = const [];

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch());
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch([String? overrideQuery]) async {
    final q = (overrideQuery ?? _queryCtrl.text).trim();
    if (q.isEmpty &&
        (_advAuthor ?? '').isEmpty &&
        (_advTitle ?? '').isEmpty &&
        (_advIsbn ?? '').isEmpty) {
      return;
    }
    if (overrideQuery != null) {
      _queryCtrl.text = overrideQuery;
    }
    setState(() {
      _loading = true;
      _hasSearched = true;
      _errorMessage = null;
    });
    if (q.isNotEmpty) {
      await widget.repository.addRecentSearch(q);
    }

    List<OnlineBookResult> found = [];
    String? errorMessage;
    try {
      found = await widget.searchService.searchBooks(
        query: q,
        authorFilter: _advAuthor,
        titleFilter: _advTitle,
        isbnFilter: _advIsbn,
        languageFilter: _languageFilter,
        yearFrom: _yearRange.start.round() > 1900
            ? _yearRange.start.round()
            : null,
        yearTo: _yearRange.end.round() < 2030 ? _yearRange.end.round() : null,
        genreFilter: _genreFilter,
        sort: _sort,
        googleApiKey: widget.repository.settings.googleBooksApiKey,
      );
    } on CatalogRateLimitException catch (error) {
      errorMessage = error.userMessage;
    }

    if (!mounted) return;
    setState(() {
      _results = found;
      _errorMessage = errorMessage;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final recent = widget.repository.recentSearches;
        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.searchOnline),
            actions: [
              IconButton(
                tooltip: context.l10n.scanBarcodeTooltip,
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () => context.push('/add-book/scanner'),
              ),
              IconButton(
                tooltip: context.l10n.advancedSearchTooltip,
                icon: const Icon(Icons.manage_search_rounded),
                onPressed: () => _openAdvancedSearchDialog(context),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _queryCtrl,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              hintText: context.l10n.searchTitleAuthorIsbn,
                            ),
                            onSubmitted: (_) => _runSearch(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _loading ? null : () => _runSearch(),
                          child: Text(context.l10n.search),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          DropdownButton<OnlineSearchSort>(
                            value: _sort,
                            underline: const SizedBox.shrink(),
                            items: [
                              for (final s in OnlineSearchSort.values)
                                DropdownMenuItem(
                                  value: s,
                                  child: Text(context.l10n.sortOrder(s.label)),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _sort = v);
                                if (_hasSearched) _runSearch();
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: Text(
                              _languageFilter == null
                                  ? context.l10n.searchLanguage
                                  : ReadlogCatalogs.languageLabel(
                                      _languageFilter,
                                    ),
                            ),
                            selected: _languageFilter != null,
                            onSelected: (_) => _openFiltersSheet(context),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: Text(
                              context.l10n.yearRange(
                                _yearRange.start.round(),
                                _yearRange.end.round(),
                              ),
                            ),
                            selected:
                                _yearRange.start > 1900 ||
                                _yearRange.end < 2030,
                            onSelected: (_) => _openFiltersSheet(context),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: Text(_genreFilter ?? context.l10n.genre),
                            selected: _genreFilter != null,
                            onSelected: (_) => _openFiltersSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!_hasSearched && recent.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.recentSearches,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: widget.repository.clearRecentSearches,
                            child: Text(context.l10n.clearAll),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final q in recent)
                            ActionChip(
                              label: Text(q),
                              onPressed: () => _runSearch(q),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_errorMessage!, textAlign: TextAlign.center),
                    ),
                  ),
                )
              else if (_hasSearched && _results.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      context.l10n.noOnlineResults,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (context, i) {
                      final r = _results[i];
                      final inLibrary = widget.repository.isBookInLibrary(
                        isbn13: r.isbn13,
                        isbn10: r.isbn10,
                        title: r.title,
                      );
                      return _OnlineResultCard(
                        result: r,
                        inLibrary: inLibrary,
                        onAdd: () => _addOnlineResult(context, r),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addOnlineResult(
    BuildContext context,
    OnlineBookResult result,
  ) async {
    final repo = widget.repository;
    final defaultShelf =
        repo.shelfBySlug(ShelfSlug.toRead) ?? repo.shelves.first;
    var shelfId = defaultShelf.id;
    var format = BookFormat.paperback;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(ctx.l10n.addBookNamed(result.title)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: shelfId,
                decoration: InputDecoration(labelText: ctx.l10n.shelf),
                items: [
                  for (final s in repo.shelves)
                    DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => shelfId = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<BookFormat>(
                initialValue: format,
                decoration: InputDecoration(labelText: ctx.l10n.bookType),
                items: [
                  for (final f in BookFormat.values)
                    DropdownMenuItem(value: f, child: Text(f.label)),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => format = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.add),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await repo.upsertBook(
        result.toBook(id: const Uuid().v4(), shelfId: shelfId, format: format),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.bookSavedToLibrary(result.title)),
          ),
        );
      }
    }
  }

  Future<void> _openFiltersSheet(BuildContext context) async {
    var lang = _languageFilter;
    var range = _yearRange;
    var genre = _genreFilter;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ctx.l10n.searchFilters,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => setModalState(() {
                        lang = null;
                        range = const RangeValues(1900, 2030);
                        genre = null;
                      }),
                      child: Text(ctx.l10n.clear),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: lang,
                  decoration: InputDecoration(labelText: ctx.l10n.byLanguage),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(ctx.l10n.allFormats),
                    ),
                    for (final e in ReadlogCatalogs.languages.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setModalState(() => lang = v),
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.l10n.publicationYearRange(
                    range.start.round(),
                    range.end.round(),
                  ),
                ),
                RangeSlider(
                  values: range,
                  min: 1900,
                  max: 2030,
                  divisions: 130,
                  onChanged: (v) => setModalState(() => range = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: genre,
                  decoration: InputDecoration(labelText: ctx.l10n.byGenre),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(ctx.l10n.allFormats),
                    ),
                    for (final g in widget.repository.genresCatalog)
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (v) => setModalState(() => genre = v),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() {
                        _languageFilter = lang;
                        _yearRange = range;
                        _genreFilter = genre;
                      });
                      Navigator.pop(ctx);
                      _runSearch();
                    },
                    child: Text(ctx.l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAdvancedSearchDialog(BuildContext context) async {
    final titleCtrl = TextEditingController(text: _advTitle);
    final authorCtrl = TextEditingController(text: _advAuthor);
    final isbnCtrl = TextEditingController(text: _advIsbn);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.advancedSearch),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: ctx.l10n.title),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: authorCtrl,
              decoration: InputDecoration(labelText: ctx.l10n.author),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: isbnCtrl,
              decoration: InputDecoration(labelText: ctx.l10n.isbn),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _advTitle = titleCtrl.text.trim();
                _advAuthor = authorCtrl.text.trim();
                _advIsbn = isbnCtrl.text.trim();
              });
              Navigator.pop(ctx);
              _runSearch();
            },
            child: Text(ctx.l10n.search),
          ),
        ],
      ),
    );
    titleCtrl.dispose();
    authorCtrl.dispose();
    isbnCtrl.dispose();
  }
}

class _OnlineResultCard extends StatelessWidget {
  const _OnlineResultCard({
    required this.result,
    required this.inLibrary,
    required this.onAdd,
  });

  final OnlineBookResult result;
  final bool inLibrary;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: result.coverUrl != null
                  ? Image.network(
                      result.coverUrl!,
                      width: 60,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 60,
                        height: 90,
                        color: Colors.blueGrey.shade800,
                        child: const Icon(Icons.book),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 90,
                      color: Colors.blueGrey.shade800,
                      child: const Icon(Icons.book),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          result.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (inLibrary)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            context.l10n.inLibrary,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(result.primaryAuthor),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (result.publishedYear != null)
                        '${result.publishedYear}',
                      if (result.pageCount != null) '${result.pageCount} pág.',
                      if (result.languageCode != null)
                        ReadlogCatalogs.languageLabel(result.languageCode),
                      if (result.seriesName != null) result.seriesName!,
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: onAdd,
              child: Text(inLibrary ? context.l10n.addCopy : context.l10n.add),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. Agregar Manualmente
// ============================================================================

class ManualBookFormScreen extends StatefulWidget {
  const ManualBookFormScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ManualBookFormScreen> createState() => _ManualBookFormScreenState();
}

class _ManualBookFormScreenState extends State<ManualBookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _authorsCtrl = TextEditingController();
  final _seriesCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _pagesCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _isbnCtrl = TextEditingController();
  final _publisherCtrl = TextEditingController();
  final _pubDateCtrl = TextEditingController();
  final _extRatingCtrl = TextEditingController();
  final _coverUrlCtrl = TextEditingController();

  late String _shelfId;
  BookFormat _format = BookFormat.paperback;
  String? _languageCode;
  final Set<String> _selectedGenres = {};
  DateTime? _startedAt;
  DateTime? _finishedAt;
  String? _localCoverPath;

  @override
  void initState() {
    super.initState();
    final repo = widget.repository;
    _shelfId = (repo.shelfBySlug(ShelfSlug.toRead) ?? repo.shelves.first).id;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorsCtrl.dispose();
    _seriesCtrl.dispose();
    _descCtrl.dispose();
    _pagesCtrl.dispose();
    _tagsCtrl.dispose();
    _isbnCtrl.dispose();
    _publisherCtrl.dispose();
    _pubDateCtrl.dispose();
    _extRatingCtrl.dispose();
    _coverUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now().toUtc();
    final id = const Uuid().v4();

    String? persistedCover;
    if (_localCoverPath != null) {
      persistedCover = await widget.repository.coverService.persistLocalImage(
        _localCoverPath!,
        id,
        suffix: 'cover',
      );
    }

    final isbnClean = _isbnCtrl.text.replaceAll(RegExp(r'[^0-9Xx]'), '');
    final book = Book(
      id: id,
      title: _titleCtrl.text.trim(),
      authors: _authorsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      seriesName: _seriesCtrl.text.trim().isEmpty
          ? null
          : _seriesCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      shelfId: _shelfId,
      format: _format,
      pageCount: int.tryParse(_pagesCtrl.text.trim()),
      startedAt: _startedAt,
      finishedAt: _finishedAt,
      genres: _selectedGenres.toList(),
      tags: _tagsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      isbn13: isbnClean.length == 13 ? isbnClean : null,
      isbn10: isbnClean.length == 10 ? isbnClean : null,
      publisher: _publisherCtrl.text.trim().isEmpty
          ? null
          : _publisherCtrl.text.trim(),
      publishedDate: _pubDateCtrl.text.trim().isEmpty
          ? null
          : _pubDateCtrl.text.trim(),
      languageCode: _languageCode,
      averageExternalRating: double.tryParse(_extRatingCtrl.text.trim()),
      coverUrl: _coverUrlCtrl.text.trim().isEmpty
          ? null
          : _coverUrlCtrl.text.trim(),
      localCoverPath: persistedCover,
      createdAt: now,
      updatedAt: now,
    );

    await widget.repository.upsertBook(book);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final df = DateFormat('dd/MM/yyyy');
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.addManually),
        actions: [TextButton(onPressed: _save, child: Text(context.l10n.save))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              context.l10n.bookDetails,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final res = await FilePicker.pickFiles(
                      type: FileType.image,
                    );
                    if (res.isNotEmpty && res.single.path != null) {
                      setState(() => _localCoverPath = res.single.path);
                    }
                  },
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    _localCoverPath != null
                        ? context.l10n.coverSelected
                        : context.l10n.coverFromFile,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _coverUrlCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.coverUrlOptional,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.titleRequired,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.enterTitle
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _authorsCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.authorsSeparatedByCommaLabel,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _shelfId,
                    decoration: InputDecoration(labelText: context.l10n.shelf),
                    items: [
                      for (final s in repo.shelves)
                        DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _shelfId = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<BookFormat>(
                    initialValue: _format,
                    decoration: InputDecoration(
                      labelText: context.l10n.bookType,
                    ),
                    items: [
                      for (final f in BookFormat.values)
                        DropdownMenuItem(value: f, child: Text(f.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _format = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _pagesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.totalPages,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _seriesCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.seriesNameLabel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startedAt ?? DateTime.now(),
                        firstDate: DateTime(1950),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) setState(() => _startedAt = picked);
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(
                      _startedAt == null
                          ? context.l10n.startDate
                          : context.l10n.startDateValue(df.format(_startedAt!)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _finishedAt ?? DateTime.now(),
                        firstDate: DateTime(1950),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) setState(() => _finishedAt = picked);
                    },
                    icon: const Icon(Icons.event_available_outlined, size: 16),
                    label: Text(
                      _finishedAt == null
                          ? context.l10n.endDate
                          : context.l10n.endDateValue(df.format(_finishedAt!)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: context.l10n.description),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.genres,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final g in repo.genresCatalog.take(18))
                  FilterChip(
                    label: Text(g),
                    selected: _selectedGenres.contains(g),
                    onSelected: (sel) => setState(() {
                      sel ? _selectedGenres.add(g) : _selectedGenres.remove(g);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tagsCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.tagsSeparatedByComma,
              ),
            ),
            const Divider(height: 28),
            Text(
              context.l10n.publicationDetails,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _isbnCtrl,
              decoration: InputDecoration(labelText: context.l10n.isbn),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _publisherCtrl,
              decoration: InputDecoration(labelText: context.l10n.publisher),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _pubDateCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.publicationDate,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    initialValue: _languageCode,
                    decoration: InputDecoration(
                      labelText: context.l10n.language,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(context.l10n.unspecified),
                      ),
                      for (final e in ReadlogCatalogs.languages.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => setState(() => _languageCode = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _extRatingCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.externalAverageRating,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(context.l10n.saveToLibrary),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. Explorar / Recomendaciones (Open Library + Google Books)
// ============================================================================

class ExploreRecommendationsScreen extends StatefulWidget {
  const ExploreRecommendationsScreen({
    super.key,
    required this.repository,
    required this.searchService,
  });

  final ReadlogRepository repository;
  final BookSearchService searchService;

  @override
  State<ExploreRecommendationsScreen> createState() =>
      _ExploreRecommendationsScreenState();
}

class _ExploreRecommendationsScreenState
    extends State<ExploreRecommendationsScreen> {
  String _period = 'monthly';
  bool _loading = true;
  List<RecommendationShelf> _shelves = const [];
  String? _warning;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await widget.searchService.fetchRecommendations(
      period: _period,
      googleApiKey: widget.repository.settings.googleBooksApiKey,
    );
    if (!mounted) return;
    setState(() {
      _shelves = res.shelves;
      _warning = res.warning;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.exploreRecommendations),
        actions: [
          IconButton(
            tooltip: context.l10n.searchOnline,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/add-book/online'),
          ),
          IconButton(
            tooltip: context.l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'weekly',
                  label: Text(context.l10n.weekly),
                ),
                ButtonSegment(
                  value: 'monthly',
                  label: Text(context.l10n.monthly),
                ),
                ButtonSegment(
                  value: 'yearly',
                  label: Text(context.l10n.lastYear),
                ),
              ],
              selected: {_period},
              onSelectionChanged: (s) {
                setState(() => _period = s.first);
                _load();
              },
            ),
          ),
          if (_warning != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                _warning!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _shelves.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.l10n.exploreOfflineError),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _load,
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _shelves.length,
                    itemBuilder: (context, idx) {
                      final shelf = _shelves[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shelf.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              shelf.subtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 225,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: shelf.books.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, i) {
                                  final b = shelf.books[i];
                                  final inLib = widget.repository
                                      .isBookInLibrary(
                                        isbn13: b.isbn13,
                                        isbn10: b.isbn10,
                                        title: b.title,
                                      );
                                  return SizedBox(
                                    width: 112,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: b.coverUrl != null
                                                  ? Image.network(
                                                      b.coverUrl!,
                                                      width: 112,
                                                      height: 158,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, _, _) =>
                                                          Container(
                                                            width: 112,
                                                            height: 158,
                                                            color: Colors
                                                                .blueGrey
                                                                .shade800,
                                                            child: const Icon(
                                                              Icons.book,
                                                            ),
                                                          ),
                                                    )
                                                  : Container(
                                                      width: 112,
                                                      height: 158,
                                                      color: Colors
                                                          .blueGrey
                                                          .shade800,
                                                      child: const Icon(
                                                        Icons.book,
                                                      ),
                                                    ),
                                            ),
                                            Positioned(
                                              right: 4,
                                              bottom: 4,
                                              child: IconButton.filled(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: Icon(
                                                  inLib
                                                      ? Icons.check
                                                      : Icons.add,
                                                  size: 16,
                                                ),
                                                onPressed: () async {
                                                  final targetShelf =
                                                      widget.repository
                                                          .shelfBySlug(
                                                            ShelfSlug.toRead,
                                                          ) ??
                                                      widget
                                                          .repository
                                                          .shelves
                                                          .first;
                                                  await widget.repository
                                                      .upsertBook(
                                                        b.toBook(
                                                          id: const Uuid().v4(),
                                                          shelfId:
                                                              targetShelf.id,
                                                        ),
                                                      );
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          '"${b.title}" añadido.',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          b.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          b.primaryAuthor,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
