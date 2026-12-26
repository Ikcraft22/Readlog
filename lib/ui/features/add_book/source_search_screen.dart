import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/book_search_service.dart';
import '../../../data/services/book_source_search_service.dart';
import '../../../data/services/ebook_import_service.dart';
import '../../../data/services/google_site_search_service.dart';
import '../../../data/services/source_book_result.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/book_source.dart';
import '../../../l10n/context_localizations.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Buscador de libros gratuitos con selector de fuente.
///
/// Las fuentes `api` (Gutenberg, Open Library, Internet Archive)
/// devuelven resultados importables; las fuentes `site:` muestran los
/// resultados de Google Custom Search o, sin credenciales, un botón que
/// abre `site:<dominio> <título>` en el navegador.
///
/// El resultado importado se queda en pantalla: su botón cambia de
/// «Descargar» a «Leer» y abre el lector del libro.
class SourceSearchScreen extends StatefulWidget {
  const SourceSearchScreen({
    super.key,
    required this.repository,
    required this.searchService,
    required this.importer,
    this.attachBookId,
  });

  final ReadlogRepository repository;
  final BookSourceSearchService searchService;
  final EbookImportService importer;

  /// Si se indica, los EPUB descargados se adjuntan a este libro
  /// («Agregar Ebook») en vez de crear uno nuevo.
  final String? attachBookId;

  @override
  State<SourceSearchScreen> createState() => _SourceSearchScreenState();
}

class _SourceSearchScreenState extends State<SourceSearchScreen> {
  final _queryCtrl = TextEditingController();

  bool _loading = false;
  bool _hasSearched = false;
  bool _webFallback = false;
  String? _errorMessage;
  List<SourceBookResult> _results = const [];
  BookSource? _source;

  /// '${sourceId}:${resultId}' -> id del libro importado.
  final Map<String, String> _importedBookIds = {};
  final Set<String> _importing = {};

  List<BookSource> get _enabledSources => [
    for (final source in widget.repository.settings.bookSources)
      if (source.enabled &&
          (source.kind == BookSourceKind.api || source.domain.isNotEmpty))
        source,
  ];

  @override
  void initState() {
    super.initState();
    _source = _enabledSources.firstOrNull;
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final query = _queryCtrl.text.trim();
    final source = _source;
    if (query.isEmpty || _loading || source == null) return;
    setState(() {
      _loading = true;
      _hasSearched = true;
      _errorMessage = null;
      _webFallback = false;
      _results = const [];
    });

    List<SourceBookResult>? found;
    String? errorMessage;
    final l10n = context.l10n;
    final settings = widget.repository.settings;
    try {
      found = await widget.searchService.search(
        source,
        query,
        googleApiKey: settings.googleCseApiKey,
        googleCx: settings.googleCseCx,
      );
      if (found != null) {
        await widget.repository.addRecentSearch(query);
      }
    } on CatalogRateLimitException catch (error) {
      errorMessage = error.userMessage;
    } on TimeoutException {
      errorMessage = l10n.sourceSearchError;
    } on FormatException {
      errorMessage = l10n.sourceSearchError;
    }

    if (!mounted) return;
    setState(() {
      _results = found ?? const [];
      _webFallback = found == null;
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

  String _resultKey(SourceBookResult result) => '${result.sourceId}:${result.id}';

  Future<void> _import(SourceBookResult result) async {
    final download = result.downloadEpub;
    if (download == null || _importing.contains(_resultKey(result))) return;
    setState(() => _importing.add(_resultKey(result)));
    try {
      final attach = _attachBook;
      final book = attach == null
          ? await widget.importer.importDownloadedEpub(
              download: download,
              title: result.title,
              authors: result.authors,
              coverUrl: result.coverUrl,
              languageCode: result.language,
            )
          : await widget.importer.attachDownloaded(
              attach,
              download,
              coverUrl: result.coverUrl,
              languageCode: result.language,
            );
      if (!mounted) return;
      setState(() => _importedBookIds[_resultKey(result)] = book.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.sourceAddedToReading(book.title)),
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.sourceImportError)),
      );
    } finally {
      if (mounted) setState(() => _importing.remove(_resultKey(result)));
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final sources = _enabledSources;
    final source = _source;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.freeLibrariesTitle)),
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
          if (sources.length > 1)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final item in sources)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.name),
                        selected: item.id == source?.id,
                        onSelected: (_) => setState(() {
                          _source = item;
                          _results = const [];
                          _hasSearched = false;
                          _errorMessage = null;
                          _webFallback = false;
                        }),
                      ),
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
          else if (_webFallback)
            Expanded(
              child: _WebFallbackBody(
                source: source,
                query: _queryCtrl.text.trim(),
                onOpenGoogle: () => _openUrl(
                  GoogleSiteSearchService.searchUrl(
                    source?.domain ?? '',
                    _queryCtrl.text,
                  ),
                ),
              ),
            )
          else if (_hasSearched && _results.isEmpty)
            Expanded(
              child: Center(child: Text(context.l10n.sourceNoResults)),
            )
          else if (sources.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    context.l10n.noBookSourcesEnabled,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final result = _results[index];
                  return _SourceResultCard(
                    result: result,
                    sourceName: _sourceName(result.sourceId),
                    importing: _importing.contains(_resultKey(result)),
                    importedBookId: _importedBookIds[_resultKey(result)],
                    onDownload: () => _import(result),
                    onRead: (bookId) => context.push('/book/$bookId/read'),
                    onOpen: () =>
                        result.detailUrl != null ? _openUrl(result.detailUrl!) : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  String _sourceName(String sourceId) {
    for (final source in widget.repository.settings.bookSources) {
      if (source.id == sourceId) return source.name;
    }
    return sourceId;
  }
}

class _WebFallbackBody extends StatelessWidget {
  const _WebFallbackBody({
    required this.source,
    required this.query,
    required this.onOpenGoogle,
  });

  final BookSource? source;
  final String query;
  final VoidCallback onOpenGoogle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.siteSearchNeedsGoogle(query, source?.domain ?? ''),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.openInBrowser),
              onPressed: onOpenGoogle,
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceResultCard extends StatelessWidget {
  const _SourceResultCard({
    required this.result,
    required this.sourceName,
    required this.importing,
    required this.importedBookId,
    required this.onDownload,
    required this.onRead,
    required this.onOpen,
  });

  final SourceBookResult result;
  final String sourceName;
  final bool importing;
  final String? importedBookId;
  final VoidCallback onDownload;
  final void Function(String bookId) onRead;
  final VoidCallback? onOpen;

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
            _Cover(coverUrl: result.coverUrl),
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
                      _Badge(label: sourceName),
                      if (result.canDownload)
                        _Badge(label: l10n.freeBadge),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _actionButton(context, context.l10n),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context, AppLocalizations l10n) {
    final bookId = importedBookId;
    if (bookId != null) {
      return FilledButton.tonalIcon(
        icon: const Icon(Icons.menu_book_outlined),
        label: Text(l10n.read),
        onPressed: () => onRead(bookId),
      );
    }
    if (result.canDownload) {
      return FilledButton.tonalIcon(
        icon: importing
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_outlined),
        label: Text(importing ? l10n.importing : l10n.download),
        onPressed: importing ? null : onDownload,
      );
    }
    return IconButton(
      icon: const Icon(Icons.open_in_new_rounded),
      tooltip: context.l10n.openInBrowser,
      onPressed: onOpen,
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final cover = coverUrl;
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
