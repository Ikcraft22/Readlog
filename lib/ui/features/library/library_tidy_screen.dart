import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/use_cases/library_deduplicator.dart';
import '../../../l10n/context_localizations.dart';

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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.tidyUndone)));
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
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text(l10n.tidyLibraryEmpty)),
                ),
              for (final s in suggestions) _buildSuggestion(context, s),
            ],
          ),
        );
      },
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
                      onSelected: (_) =>
                          setState(() => _chosen[key] = variant),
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
