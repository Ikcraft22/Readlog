import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/book_search_service.dart';
import '../../../data/services/ebook_import_service.dart';
import '../../../data/services/gutenberg_service.dart';
import '../../../domain/models/book.dart';
import '../../../l10n/context_localizations.dart';

/// Búsqueda en Project Gutenberg (vía Gutendex) con descarga del EPUB.
///
/// El resultado se queda en pantalla tras importarlo: su botón cambia de
/// «Descargar» a «Leer» y abre el lector del libro.
class GutenbergSearchScreen extends StatefulWidget {
  const GutenbergSearchScreen({
    super.key,
    required this.repository,
    required this.gutenberg,
    required this.importer,
    this.attachBookId,
  });

  final ReadlogRepository repository;
  final GutenbergService gutenberg;
  final EbookImportService importer;

  /// Si se indica, los EPUB descargados se adjuntan a este libro
  /// («Agregar Ebook») en vez de crear uno nuevo.
  final String? attachBookId;

  @override
  State<GutenbergSearchScreen> createState() => _GutenbergSearchScreenState();
}

class _GutenbergSearchScreenState extends State<GutenbergSearchScreen> {
  final _queryCtrl = TextEditingController();

  bool _loading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  List<GutenbergBookResult> _results = const [];

  /// id de Gutendex -> id del libro importado.
  final Map<int, String> _importedBookIds = {};
  final Set<int> _importing = {};

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final query = _queryCtrl.text.trim();
    if (query.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _hasSearched = true;
      _errorMessage = null;
    });

    List<GutenbergBookResult> found = [];
    String? errorMessage;
    final l10n = context.l10n;
    try {
      found = await widget.gutenberg.searchBooks(query);
      await widget.repository.addRecentSearch(query);
    } on CatalogRateLimitException catch (error) {
      errorMessage = error.userMessage;
    } on TimeoutException {
      errorMessage = l10n.gutenbergSearchError;
    } on FormatException {
      errorMessage = l10n.gutenbergSearchError;
    }

    if (!mounted) return;
    setState(() {
      _results = found;
      _errorMessage = errorMessage;
      _loading = false;
    });
  }

  Book? get _attachBook {
    final id = widget.attachBookId;
    if (id == null) return null;
    for (final book in widget.repository.books) {
      if (book.id == id) return book;
    }
    return null;
  }

  Future<void> _import(GutenbergBookResult result) async {
    if (_importing.contains(result.id)) return;
    setState(() => _importing.add(result.id));
    try {
      final attach = _attachBook;
      final book = attach == null
          ? await widget.importer.importFromGutenberg(result)
          : await widget.importer.attachFromGutenberg(attach, result);
      if (!mounted) return;
      setState(() => _importedBookIds[result.id] = book.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.gutenbergAddedToReading(book.title)),
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.gutenbergImportError)),
      );
    } finally {
      if (mounted) setState(() => _importing.remove(result.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.gutenbergSearchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _queryCtrl,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: context.l10n.searchTitleAuthorIsbn,
                    ),
                    onSubmitted: (_) => _runSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _runSearch,
                  child: Text(context.l10n.search),
                ),
              ],
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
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
              child: Center(child: Text(context.l10n.gutenbergNoResults)),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final result = _results[index];
                  return _GutenbergResultCard(
                    result: result,
                    importing: _importing.contains(result.id),
                    importedBookId: _importedBookIds[result.id],
                    onDownload: () => _import(result),
                    onRead: (bookId) => context.push('/book/$bookId/read'),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _GutenbergResultCard extends StatelessWidget {
  const _GutenbergResultCard({
    required this.result,
    required this.importing,
    required this.importedBookId,
    required this.onDownload,
    required this.onRead,
  });

  final GutenbergBookResult result;
  final bool importing;
  final String? importedBookId;
  final VoidCallback onDownload;
  final void Function(String bookId) onRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authors = result.authors.join(', ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Cover(result: result),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (authors.isNotEmpty)
                    Text(
                      authors,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      _Badge(label: l10n.gutenbergFreeBadge),
                      if (result.downloadCount != null)
                        Text(
                          l10n.gutenbergDownloads(result.downloadCount!),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _actionButton(context),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context) {
    final l10n = context.l10n;
    final bookId = importedBookId;
    if (bookId != null) {
      return FilledButton.tonalIcon(
        icon: const Icon(Icons.menu_book_outlined),
        label: Text(l10n.gutenbergRead),
        onPressed: () => onRead(bookId),
      );
    }
    return FilledButton.tonalIcon(
      icon: importing
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.download_outlined),
      label: Text(importing ? l10n.gutenbergImporting : l10n.gutenbergDownload),
      onPressed: importing ? null : onDownload,
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.result});

  final GutenbergBookResult result;

  @override
  Widget build(BuildContext context) {
    final cover = result.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 48,
        height: 72,
        child: cover == null
            ? const _Placeholder()
            : Image.network(
                cover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _Placeholder(),
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : const _Placeholder(),
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book_outlined,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer),
      ),
    );
  }
}
