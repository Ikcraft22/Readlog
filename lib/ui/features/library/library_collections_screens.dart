import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/reading_activity.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/book_cover_widget.dart';

class SeriesListScreen extends StatelessWidget {
  const SeriesListScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final books = repository.books;
        final seriesMap = <String, List<Book>>{};
        final standalone = <Book>[];

        for (final b in books) {
          final name = b.seriesName?.trim();
          if (name == null || name.isEmpty) {
            standalone.add(b);
          } else {
            seriesMap.putIfAbsent(name, () => []).add(b);
          }
        }
        for (final s in repository.series) {
          seriesMap.putIfAbsent(s.name, () => []);
        }

        for (final name in seriesMap.keys) {
          seriesMap[name]!.sort((a, b) {
            final ai = a.seriesIndex;
            final bi = b.seriesIndex;
            if (ai != null && bi != null) return ai.compareTo(bi);
            if (ai != null) return -1;
            if (bi != null) return 1;
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
          });
        }
        final sortedSeries = seriesMap.keys.toList()..sort();

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.series),
            actions: [
              IconButton(
                tooltip: context.l10n.createSeries,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _createSeriesDialog(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final name in sortedSeries)
                Builder(
                  builder: (context) {
                    final group = seriesMap[name]!;
                    final totalKey = name.trim().toLowerCase();
                    final expectedTotal =
                        repository.seriesTotalCounts[totalKey];
                    final maxIndex = group
                        .map((b) => b.seriesIndex?.ceil() ?? 0)
                        .fold<int>(0, (a, b) => a > b ? a : b);
                    final targetTotal = expectedTotal ?? maxIndex;
                    final missing = targetTotal > group.length
                        ? targetTotal - group.length
                        : 0;
                    final countLabel = expectedTotal != null
                        ? '${group.length} / $expectedTotal libros'
                        : context.l10n.seriesBooksCount(group.length);
                    final subtitle = missing > 0
                        ? '$countLabel · faltan $missing'
                        : countLabel;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(subtitle),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar serie',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _editSeriesDialog(
                                context,
                                name,
                                expectedTotal,
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded),
                          ],
                        ),
                        children: [
                          for (final b in group)
                            ListTile(
                              leading: BookCoverThumbnail(
                                book: b,
                                width: 36,
                                height: 54,
                              ),
                              title: Text(b.title),
                              subtitle: Text(
                                b.seriesIndex != null
                                    ? '#${b.seriesIndex!.toStringAsFixed(b.seriesIndex! % 1 == 0 ? 0 : 1)} · ${b.primaryAuthor}'
                                    : b.primaryAuthor,
                              ),
                              onTap: () => context.push('/book/${b.id}'),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              Card(
                child: ExpansionTile(
                  initiallyExpanded: sortedSeries.isEmpty,
                  title: Text(
                    context.l10n.standaloneBooks,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    context.l10n.standaloneBooksCount(standalone.length),
                  ),
                  children: [
                    for (final b in standalone)
                      ListTile(
                        leading: BookCoverThumbnail(
                          book: b,
                          width: 36,
                          height: 54,
                        ),
                        title: Text(b.title),
                        subtitle: Text(b.primaryAuthor),
                        trailing: IconButton(
                          tooltip: 'Asignar a serie',
                          icon: const Icon(Icons.playlist_add_rounded),
                          onPressed: () => _assignToSeriesDialog(
                            context,
                            b,
                            sortedSeries,
                          ),
                        ),
                        onTap: () => context.push('/book/${b.id}'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editSeriesDialog(
    BuildContext context,
    String currentName,
    int? currentTotal,
  ) async {
    var name = currentName;
    var totalText = currentTotal?.toString() ?? '';
    final result = await showDialog<(String, int?)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar serie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: currentName,
              autofocus: true,
              decoration: InputDecoration(labelText: context.l10n.seriesName),
              onChanged: (v) => name = v,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: totalText,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total de libros en la serie (opcional)',
              ),
              onChanged: (v) => totalText = v.trim(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              (name.trim(), int.tryParse(totalText)),
            ),
            child: Text(dialogContext.l10n.save),
          ),
        ],
      ),
    );
    if (result == null || result.$1.isEmpty) return;
    final newName = result.$1;
    final newTotal = result.$2;
    if (newName != currentName) {
      await repository.renameSeries(currentName, newName);
    }
    await repository.setSeriesTotalCount(
      newName.trim().toLowerCase(),
      newTotal,
    );
  }

  Future<void> _assignToSeriesDialog(
    BuildContext context,
    Book book,
    List<String> existingSeries,
  ) async {
    var selectedName = existingSeries.isNotEmpty ? existingSeries.first : '';
    var indexText = '';
    final result = await showDialog<(String, double?)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Asignar a serie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (existingSeries.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: selectedName,
                decoration: InputDecoration(labelText: context.l10n.seriesName),
                items: [
                  for (final s in existingSeries)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) {
                  if (v != null) selectedName = v;
                },
              )
            else
              TextField(
                autofocus: true,
                decoration: InputDecoration(labelText: context.l10n.seriesName),
                onChanged: (v) => selectedName = v.trim(),
              ),
            const SizedBox(height: 12),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Número en la serie (opcional)',
              ),
              onChanged: (v) => indexText = v.trim(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              (selectedName.trim(), double.tryParse(indexText)),
            ),
            child: Text(dialogContext.l10n.save),
          ),
        ],
      ),
    );
    if (result == null || result.$1.isEmpty) return;
    await repository.upsertBook(
      book.copyWith(seriesName: result.$1, seriesIndex: result.$2),
      cacheCover: false,
    );
  }

  Future<void> _createSeriesDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SeriesNameDialog(),
    );
    if (name != null && name.isNotEmpty) {
      await repository.upsertSeries(
        BookSeries(
          id: const Uuid().v4(),
          name: name,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
  }
}

class _SeriesNameDialog extends StatefulWidget {
  const _SeriesNameDialog();

  @override
  State<_SeriesNameDialog> createState() => _SeriesNameDialogState();
}

class _SeriesNameDialogState extends State<_SeriesNameDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.newSeries),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        decoration: InputDecoration(labelText: context.l10n.seriesName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: Text(context.l10n.create),
        ),
      ],
    );
  }
}

class QuotesAndNotesScreen extends StatefulWidget {
  const QuotesAndNotesScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<QuotesAndNotesScreen> createState() => _QuotesAndNotesScreenState();
}

class _QuotesAndNotesScreenState extends State<QuotesAndNotesScreen> {
  String _query = '';
  QuoteNoteKind? _kindFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final booksById = {for (final b in widget.repository.books) b.id: b};
        final filtered = widget.repository.quotes.where((q) {
          if (_kindFilter != null && q.kind != _kindFilter) return false;
          if (_query.trim().isNotEmpty) {
            final lower = _query.toLowerCase();
            final bookTitle = booksById[q.bookId]?.title.toLowerCase() ?? '';
            return q.content.toLowerCase().contains(lower) ||
                bookTitle.contains(lower);
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.quotesAndNotes)),
          floatingActionButton: widget.repository.books.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addQuoteDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.newQuoteNote),
                ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: context.l10n.searchQuotesHint,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.all),
                          selected: _kindFilter == null,
                          onSelected: (_) => setState(() => _kindFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(context.l10n.quotes),
                          selected: _kindFilter == QuoteNoteKind.quote,
                          onSelected: (_) =>
                              setState(() => _kindFilter = QuoteNoteKind.quote),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(context.l10n.notes),
                          selected: _kindFilter == QuoteNoteKind.note,
                          onSelected: (_) =>
                              setState(() => _kindFilter = QuoteNoteKind.note),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(context.l10n.noQuotesNotes))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final q = filtered[i];
                          final book = booksById[q.bookId];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Icon(
                                q.kind == QuoteNoteKind.quote
                                    ? Icons.format_quote_rounded
                                    : Icons.sticky_note_2_outlined,
                              ),
                              title: Text(q.content),
                              subtitle: Text(
                                [
                                  book?.title ?? context.l10n.deletedBook,
                                  if (q.chapterIndex != null)
                                    context.l10n.ebookChapterNumber(
                                      q.chapterIndex! + 1,
                                    )
                                  else if (q.pageNumber != null)
                                    context.l10n.pageNumber(q.pageNumber!),
                                  q.kind.label,
                                ].join(' · '),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    widget.repository.deleteQuoteNote(q.id),
                              ),
                              onTap: book != null
                                  ? () => context.push('/book/${book.id}')
                                  : null,
                            ),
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

  Future<void> _addQuoteDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _NewQuoteDialog(
        repository: widget.repository,
        books: widget.repository.books,
      ),
    );
  }
}

class _NewQuoteDialog extends StatefulWidget {
  const _NewQuoteDialog({required this.repository, required this.books});

  final ReadlogRepository repository;
  final List<Book> books;

  @override
  State<_NewQuoteDialog> createState() => _NewQuoteDialogState();
}

class _NewQuoteDialogState extends State<_NewQuoteDialog> {
  late String _selectedBookId = widget.books.first.id;
  QuoteNoteKind _kind = QuoteNoteKind.quote;
  final _textCtrl = TextEditingController();
  final _pageCtrl = TextEditingController();

  @override
  void dispose() {
    _textCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_textCtrl.text.trim().isEmpty) return;
    final now = DateTime.now().toUtc();
    await widget.repository.upsertQuoteNote(
      QuoteNote(
        id: const Uuid().v4(),
        bookId: _selectedBookId,
        content: _textCtrl.text.trim(),
        pageNumber: int.tryParse(_pageCtrl.text.trim()),
        kind: _kind,
        createdAt: now,
        updatedAt: now,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.newQuoteOrNote),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedBookId,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.l10n.book),
              items: [
                for (final b in widget.books)
                  DropdownMenuItem(value: b.id, child: Text(b.title)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedBookId = v);
              },
            ),
            const SizedBox(height: 10),
            SegmentedButton<QuoteNoteKind>(
              segments: [
                ButtonSegment(
                  value: QuoteNoteKind.quote,
                  label: Text(context.l10n.quote),
                ),
                ButtonSegment(
                  value: QuoteNoteKind.note,
                  label: Text(context.l10n.notes),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _textCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: context.l10n.content),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pageCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.l10n.optionalPage),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}

class PurchaseRecordsScreen extends StatefulWidget {
  const PurchaseRecordsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<PurchaseRecordsScreen> createState() => _PurchaseRecordsScreenState();
}

class _PurchaseRecordsScreenState extends State<PurchaseRecordsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final booksById = {for (final b in widget.repository.books) b.id: b};
        final filtered = widget.repository.purchases.where((p) {
          if (_query.trim().isEmpty) return true;
          final q = _query.toLowerCase();
          final title = booksById[p.bookId]?.title.toLowerCase() ?? '';
          final store = (p.storeOrPerson ?? '').toLowerCase();
          return title.contains(q) || store.contains(q);
        }).toList();

        final totalSpent = filtered
            .where((p) => p.kind == PurchaseKind.purchase && p.price != null)
            .fold<double>(0, (sum, p) => sum + p.price!);

        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.purchaseRecords)),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: context.l10n.searchPurchaseHint,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: Text(context.l10n.purchasesTotal),
                        trailing: Text(
                          NumberFormat.currency(
                            symbol: '\$',
                            decimalDigits: 0,
                          ).format(totalSpent),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          context.l10n.noPurchaseRecords,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final r = filtered[i];
                          final book = booksById[r.bookId];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              title: Text(book?.title ?? context.l10n.book),
                              subtitle: Text(
                                [
                                  r.kind.label,
                                  if (r.storeOrPerson != null &&
                                      r.storeOrPerson!.isNotEmpty)
                                    r.storeOrPerson!,
                                  DateFormat('dd/MM/yyyy').format(r.date),
                                ].join(' · '),
                              ),
                              trailing: r.price != null
                                  ? Text(
                                      '${r.currency} ${r.price!.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                              onTap: book != null
                                  ? () => context.push('/book/${book.id}')
                                  : null,
                            ),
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
}
