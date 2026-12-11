import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/reading_activity.dart';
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

        final sortedSeries = seriesMap.keys.toList()..sort();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Series'),
            actions: [
              IconButton(
                tooltip: 'Crear serie',
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _createSeriesDialog(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final name in sortedSeries)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${seriesMap[name]!.length} libros'),
                    children: [
                      for (final b in seriesMap[name]!)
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
                ),
              Card(
                child: ExpansionTile(
                  initiallyExpanded: sortedSeries.isEmpty,
                  title: const Text(
                    'Independientes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${standalone.length} libros sin serie'),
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

  Future<void> _createSeriesDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva serie'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre de la serie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    ctrl.dispose();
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
          appBar: AppBar(title: const Text('Citas y notas')),
          floatingActionButton: widget.repository.books.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addQuoteDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nueva cita/nota'),
                ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Buscar en citas, notas o títulos...',
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Todas'),
                          selected: _kindFilter == null,
                          onSelected: (_) => setState(() => _kindFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Citas'),
                          selected: _kindFilter == QuoteNoteKind.quote,
                          onSelected: (_) =>
                              setState(() => _kindFilter = QuoteNoteKind.quote),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Notas'),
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
                    ? const Center(
                        child: Text('Aún no hay citas ni notas registradas.'),
                      )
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
                                  book?.title ?? 'Libro eliminado',
                                  if (q.pageNumber != null)
                                    'Pág. ${q.pageNumber}',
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
    final books = widget.repository.books;
    var selectedBookId = books.first.id;
    var kind = QuoteNoteKind.quote;
    final textCtrl = TextEditingController();
    final pageCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Nueva cita o nota'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedBookId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Libro'),
                  items: [
                    for (final b in books)
                      DropdownMenuItem(value: b.id, child: Text(b.title)),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedBookId = v);
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<QuoteNoteKind>(
                  segments: const [
                    ButtonSegment(
                      value: QuoteNoteKind.quote,
                      label: Text('Cita'),
                    ),
                    ButtonSegment(
                      value: QuoteNoteKind.note,
                      label: Text('Nota'),
                    ),
                  ],
                  selected: {kind},
                  onSelectionChanged: (s) =>
                      setModalState(() => kind = s.first),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: textCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Contenido'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Página (opcional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (textCtrl.text.trim().isEmpty) return;
                final now = DateTime.now().toUtc();
                await widget.repository.upsertQuoteNote(
                  QuoteNote(
                    id: const Uuid().v4(),
                    bookId: selectedBookId,
                    content: textCtrl.text.trim(),
                    pageNumber: int.tryParse(pageCtrl.text.trim()),
                    kind: kind,
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    textCtrl.dispose();
    pageCtrl.dispose();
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
          appBar: AppBar(title: const Text('Registros de compra')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Buscar por libro o tienda...',
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: const Text('Total registrado en compras'),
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
                    ? const Center(
                        child: Text(
                          'Sin registros aún. Puedes añadir compras, préstamos o regalos desde la ficha de cualquier libro.',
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
                              title: Text(book?.title ?? 'Libro'),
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
