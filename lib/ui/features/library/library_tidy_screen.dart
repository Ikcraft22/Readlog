import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/reading_activity.dart';
import '../../../domain/use_cases/library_deduplicator.dart';
import '../../../l10n/context_localizations.dart';
import '../settings/settings_search_index.dart';

/// Pantalla para unificar autores y géneros escritos de forma distinta.
///
/// Muestra una vista previa de cada sugerencia, pide confirmación antes de
/// aplicar y permite deshacer el último lote de cambios.
class LibraryTidyScreen extends StatefulWidget {
  const LibraryTidyScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<LibraryTidyScreen> createState() => _LibraryTidyScreenState();
}

class _LibraryTidyScreenState extends State<LibraryTidyScreen> {
  /// Sugerencias que la persona desmarcó.
  final Set<String> _skipped = {};

  /// Valor elegido manualmente como definitivo (solo autores).
  final Map<String, String> _chosen = {};

  /// Libros tal como estaban antes del último lote, para poder deshacerlo.
  List<Book>? _undoBooks;
  bool _working = false;

  static String _key(MergeSuggestion s) =>
      '${s.kind}:${(List<String>.of(s.variants)..sort()).join('|')}';

  MergeSuggestion _effective(MergeSuggestion s) {
    final chosen = _chosen[_key(s)];
    if (chosen == null || chosen == s.canonicalValue) return s;
    return MergeSuggestion(
      kind: s.kind,
      canonicalValue: chosen,
      variants: s.variants,
      affectedBookIds: s.affectedBookIds,
    );
  }

  Future<void> _apply(List<MergeSuggestion> selected) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.tidyConfirmTitle),
        content: Text(l10n.tidyConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.tidyApply(selected.length)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    final original = List<Book>.of(widget.repository.books);
    final updated = LibraryDeduplicator.applySuggestions(original, selected);
    final before = <Book>[];
    final after = <Book>[];
    for (var i = 0; i < original.length; i++) {
      // applySuggestions devuelve el mismo objeto cuando no hay cambios.
      if (!identical(original[i], updated[i])) {
        before.add(original[i]);
        after.add(updated[i]);
      }
    }
    for (final book in after) {
      await widget.repository.upsertBook(book, cacheCover: false);
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _undoBooks = before;
      _skipped.clear();
      _chosen.clear();
    });
  }

  Future<void> _undo() async {
    final books = _undoBooks;
    if (books == null) return;
    setState(() => _working = true);
    for (final book in books) {
      await widget.repository.upsertBook(book, cacheCover: false);
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _undoBooks = null;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.tidyUndone)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final l10n = context.l10n;
        final suggestions = LibraryDeduplicator.analyze(
          widget.repository.books,
        );
        final selected = [
          for (final s in suggestions)
            if (!_skipped.contains(_key(s))) _effective(s),
        ];
        return Scaffold(
          appBar: AppBar(title: Text(l10n.tidyLibraryTitle)),
          bottomNavigationBar: selected.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: _working ? null : () => _apply(selected),
                      child: Text(l10n.tidyApply(selected.length)),
                    ),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.tidyLibraryIntro),
              const SizedBox(height: 12),
              if (_undoBooks != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(l10n.tidyApplied(_undoBooks!.length)),
                    trailing: TextButton(
                      onPressed: _working ? null : _undo,
                      child: Text(l10n.tidyUndo),
                    ),
                  ),
                ),
              if (suggestions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text(l10n.tidyLibraryEmpty)),
                ),
              for (final s in suggestions) _buildSuggestion(context, s),
              ..._buildExtendedScanners(context),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildExtendedScanners(BuildContext context) {
    final books = widget.repository.books;
    final theme = Theme.of(context);

    // 1. Probable duplicates: same ISBN or same normalized title + primary author.
    final byIsbn = <String, List<Book>>{};
    final byTitleAuthor = <String, List<Book>>{};
    for (final b in books) {
      final isbn = (b.isbn13 ?? b.isbn10 ?? '').replaceAll(RegExp(r'\D'), '');
      if (isbn.length >= 10) {
        byIsbn.putIfAbsent(isbn, () => []).add(b);
      }
      final key =
          '${normalizeSearchText(b.title)}|${normalizeSearchText(b.primaryAuthor)}';
      byTitleAuthor.putIfAbsent(key, () => []).add(b);
    }
    final duplicateGroups = <String, List<Book>>{};
    for (final entry in byIsbn.entries) {
      if (entry.value.length > 1) {
        duplicateGroups['isbn:${entry.key}'] = entry.value;
      }
    }
    for (final entry in byTitleAuthor.entries) {
      if (entry.value.length > 1) {
        final ids = (entry.value.map((b) => b.id).toList()..sort()).join(',');
        duplicateGroups.putIfAbsent(ids, () => entry.value);
      }
    }

    // 2. Incomplete metadata.
    final noCover = books
        .where(
          (b) =>
              (b.localCoverPath == null || b.localCoverPath!.isEmpty) &&
              (b.coverUrl == null || b.coverUrl!.isEmpty),
        )
        .toList();
    final noPages = books
        .where((b) => b.pageCount == null || b.pageCount! <= 0)
        .toList();
    final shelfIds = widget.repository.shelves.map((s) => s.id).toSet();
    final noShelf = books.where((b) => !shelfIds.contains(b.shelfId)).toList();

    // 3. Orphan series (0 books).
    final usedSeriesNames = books
        .map((b) => b.seriesName?.trim().toLowerCase())
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toSet();
    final orphanSeries = widget.repository.series
        .where((s) => !usedSeriesNames.contains(s.name.trim().toLowerCase()))
        .toList();

    return [
      if (duplicateGroups.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text('Duplicados probables', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final group in duplicateGroups.values)
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: const Icon(Icons.copy_all_outlined),
                  title: Text(group.first.title),
                  subtitle: Text(
                    '${group.length} copias posibles · ${group.first.primaryAuthor}',
                  ),
                ),
                for (final b in group)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.only(left: 56, right: 16),
                    title: Text(b.title),
                    subtitle: Text(
                      b.isbn13 ?? b.isbn10 ?? b.primaryAuthor,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/book/${b.id}'),
                  ),
              ],
            ),
          ),
      ],
      if (noCover.isNotEmpty || noPages.isNotEmpty || noShelf.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text('Metadatos incompletos', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (noCover.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.image_not_supported_outlined),
              title: const Text('Sin portada'),
              subtitle: Text('${noCover.length} libros'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showBookListSheet(context, 'Libros sin portada', noCover),
            ),
          ),
        if (noPages.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Sin número de páginas'),
              subtitle: Text('${noPages.length} libros'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  _showBookListSheet(context, 'Libros sin páginas', noPages),
            ),
          ),
        if (noShelf.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.shelves),
              title: const Text('Sin estante asignado'),
              subtitle: Text('${noShelf.length} libros'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  _showBookListSheet(context, 'Libros sin estante', noShelf),
            ),
          ),
      ],
      if (orphanSeries.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text('Series huérfanas (0 libros)', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final s in orphanSeries)
          Card(
            child: ListTile(
              leading: const Icon(Icons.collections_bookmark_outlined),
              title: Text(s.name),
              subtitle: const Text('0 libros'),
              trailing: TextButton(
                onPressed: _working ? null : () => _deleteOrphanSeries(s),
                child: Text(context.l10n.delete),
              ),
            ),
          ),
      ],
    ];
  }

  Future<void> _deleteOrphanSeries(BookSeries series) async {
    setState(() => _working = true);
    final now = DateTime.now().toUtc();
    await widget.repository.upsertSeries(
      BookSeries(
        id: series.id,
        name: series.name,
        description: series.description,
        updatedAt: now,
        deletedAt: now,
      ),
    );
    if (mounted) setState(() => _working = false);
  }

  void _showBookListSheet(
    BuildContext context,
    String title,
    List<Book> books,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final b in books)
            ListTile(
              title: Text(b.title),
              subtitle: Text(b.primaryAuthor),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push('/book/${b.id}');
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(BuildContext context, MergeSuggestion raw) {
    final l10n = context.l10n;
    final key = _key(raw);
    final s = _effective(raw);
    final isAuthor = s.kind == 'author';
    final kindLabel = isAuthor ? l10n.tidyKindAuthor : l10n.tidyKindGenre;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: !_skipped.contains(key),
              onChanged: (value) => setState(() {
                if (value == true) {
                  _skipped.remove(key);
                } else {
                  _skipped.add(key);
                }
              }),
              title: Text('$kindLabel: ${s.canonicalValue}'),
              subtitle: Text(l10n.tidyAffectedBooks(s.affectedBookIds.length)),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final variant in s.variants)
                  if (isAuthor)
                    ChoiceChip(
                      label: Text(variant),
                      selected: variant == s.canonicalValue,
                      onSelected: (_) => setState(() => _chosen[key] = variant),
                    )
                  else
                    Chip(label: Text(variant)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
