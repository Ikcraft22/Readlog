import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/cover_storage_service.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/reading_activity.dart';
import '../../core/widgets/book_cover_widget.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({
    super.key,
    required this.repository,
    required this.bookId,
  });

  final ReadlogRepository repository;
  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _showSpinePreview = false;

  // Temporizador de lectura en vivo
  Timer? _timer;
  bool _timerRunning = false;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsedSeconds++);
      });
      setState(() => _timerRunning = true);
    }
  }

  String _formatElapsed(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final repo = widget.repository;
        final idx = repo.books.indexWhere((b) => b.id == widget.bookId);
        if (idx == -1) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle')),
            body: const Center(child: Text('Libro no encontrado.')),
          );
        }

        final book = repo.books[idx];
        final shelf = repo.shelfById(book.shelfId);
        final sessions = repo.sessions
            .where((s) => s.bookId == book.id)
            .toList();
        final quotes = repo.quotes.where((q) => q.bookId == book.id).toList();
        final purchases = repo.purchases
            .where((p) => p.bookId == book.id)
            .toList();
        final reads = repo.bookReads.where((r) => r.bookId == book.id).toList()
          ..sort((a, b) => a.readNumber.compareTo(b.readNumber));

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(book.title, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  tooltip: book.isFavorite
                      ? 'Quitar de favoritos'
                      : 'Marcar como favorito',
                  icon: Icon(
                    book.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: book.isFavorite ? const Color(0xFFF28482) : null,
                  ),
                  onPressed: () => repo.upsertBook(
                    book.copyWith(isFavorite: !book.isFavorite),
                    cacheCover: false,
                  ),
                ),
                IconButton(
                  tooltip: book.isPrivate ? 'Libro privado' : 'Libro visible',
                  icon: Icon(
                    book.isPrivate
                        ? Icons.lock_outline_rounded
                        : Icons.lock_open_rounded,
                  ),
                  onPressed: () => repo.upsertBook(
                    book.copyWith(isPrivate: !book.isPrivate),
                    cacheCover: false,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') _openEditBookDialog(context, book);
                    if (v == 'reread') await repo.startReread(book.id);
                    if (v == 'spine_photo') await _pickCustomSpine(book);
                    if (v == 'cover_photo') await _pickCustomCover(book);
                    if (v == 'delete') {
                      await repo.deleteBooks([book.id]);
                      if (context.mounted) context.pop();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Editar detalles'),
                    ),
                    PopupMenuItem(
                      value: 'reread',
                      child: Text('Iniciar relectura'),
                    ),
                    PopupMenuItem(
                      value: 'cover_photo',
                      child: Text('Cambiar portada'),
                    ),
                    PopupMenuItem(
                      value: 'spine_photo',
                      child: Text('Subir/ajustar lomo real'),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Eliminar libro',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => setState(
                                () => _showSpinePreview = !_showSpinePreview,
                              ),
                              child: Column(
                                children: [
                                  _showSpinePreview
                                      ? BookShelfItemTile(
                                          book: book,
                                          shelfSlug:
                                              shelf?.slug ?? ShelfSlug.custom,
                                          settings: repo.settings,
                                          forceSpine: true,
                                          onTap: () => setState(
                                            () => _showSpinePreview = false,
                                          ),
                                        )
                                      : BookCoverThumbnail(
                                          book: book,
                                          width: 108,
                                          height: 162,
                                        ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _showSpinePreview
                                        ? 'Ver portada'
                                        : 'Ver lomo 3D',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  if (book.subtitle != null &&
                                      book.subtitle!.isNotEmpty)
                                    Text(
                                      book.subtitle!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    book.primaryAuthor,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  DropdownButtonFormField<String>(
                                    initialValue: book.shelfId,
                                    decoration: const InputDecoration(
                                      labelText: 'Estante',
                                      isDense: true,
                                    ),
                                    items: [
                                      for (final s in repo.shelves)
                                        DropdownMenuItem(
                                          value: s.id,
                                          child: Text(s.name),
                                        ),
                                    ],
                                    onChanged: (nextShelfId) {
                                      if (nextShelfId != null) {
                                        repo.moveBooksToShelf([
                                          book.id,
                                        ], nextShelfId);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  // Calificación
                                  Wrap(
                                    spacing: 2,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      for (var star = 1; star <= 5; star++)
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints:
                                              const BoxConstraints.tightFor(
                                                width: 30,
                                                height: 30,
                                              ),
                                          icon: Icon(
                                            (book.rating ?? 0) >= star
                                                ? Icons.star_rounded
                                                : Icons.star_border_rounded,
                                            color: const Color(0xFFFFB703),
                                            size: 24,
                                          ),
                                          onPressed: () {
                                            final next =
                                                book.rating == star.toDouble()
                                                ? null
                                                : star.toDouble();
                                            repo.upsertBook(
                                              book.copyWith(
                                                rating: next,
                                                clearRating: next == null,
                                              ),
                                              cacheCover: false,
                                            );
                                          },
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Progreso + Temporizador de lectura
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      book.pageCount != null
                                          ? 'Progreso: ${book.currentPage} / ${book.pageCount} pág. (${book.progressPercent}%)'
                                          : 'Página actual: ${book.currentPage}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          _openLogSessionDialog(context, book),
                                      child: const Text('Registrar lectura'),
                                    ),
                                  ],
                                ),
                                if (book.pageCount != null &&
                                    book.pageCount! > 0) ...[
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(
                                    value: book.progressFraction,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                                const Divider(height: 20),
                                Row(
                                  children: [
                                    const Icon(Icons.timer_outlined, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatElapsed(_elapsedSeconds),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                    const Spacer(),
                                    FilledButton.tonalIcon(
                                      onPressed: _toggleTimer,
                                      icon: Icon(
                                        _timerRunning
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                                      label: Text(
                                        _timerRunning ? 'Pausar' : 'Iniciar',
                                      ),
                                    ),
                                    if (_elapsedSeconds > 0) ...[
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () {
                                          _timer?.cancel();
                                          final mins = (_elapsedSeconds / 60)
                                              .ceil()
                                              .clamp(1, 999);
                                          setState(() => _timerRunning = false);
                                          _openLogSessionDialog(
                                            context,
                                            book,
                                            prefillMinutes: mins,
                                          );
                                        },
                                        child: const Text('Guardar'),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: TabBar(
                    isScrollable: true,
                    tabs: [
                      Tab(text: 'Ficha'),
                      Tab(text: 'Sesiones'),
                      Tab(text: 'Citas y notas'),
                      Tab(text: 'Compras / Préstamos'),
                    ],
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  _BookInfoTab(book: book, reads: reads),
                  _BookSessionsTab(
                    sessions: sessions,
                    onAdd: () => _openLogSessionDialog(context, book),
                  ),
                  _BookQuotesTab(
                    quotes: quotes,
                    onAdd: () => _openAddQuoteDialog(context, book),
                    onDelete: repo.deleteQuoteNote,
                  ),
                  _BookPurchasesTab(
                    purchases: purchases,
                    onAdd: () => _openAddPurchaseDialog(context, book),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickCustomCover(Book book) async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    final path = files.isEmpty ? null : files.single.path;
    if (path == null) return;
    final saved = await widget.repository.coverService.persistLocalImage(
      path,
      book.id,
      suffix: 'cover',
    );
    if (saved == null) return;
    int? extractedColor;
    if (!kIsWeb && widget.repository.settings.extractCoverColors) {
      final bytes = await File(saved).readAsBytes();
      extractedColor = CoverStorageService.extractApproximateColor(bytes);
    }
    await widget.repository.upsertBook(
      book.copyWith(
        localCoverPath: saved,
        spineColorHex: extractedColor ?? book.spineColorHex,
      ),
      cacheCover: false,
    );
  }

  Future<void> _pickCustomSpine(Book book) async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    final path = files.isEmpty ? null : files.single.path;
    if (path == null) return;
    final saved = await widget.repository.coverService.persistLocalImage(
      path,
      book.id,
      suffix: 'spine',
    );
    if (saved == null) return;
    int? extractedColor;
    if (!kIsWeb) {
      final bytes = await File(saved).readAsBytes();
      extractedColor = CoverStorageService.extractApproximateColor(bytes);
    }
    await widget.repository.upsertBook(
      book.copyWith(
        localSpinePath: saved,
        spineColorHex: extractedColor ?? book.spineColorHex,
      ),
      cacheCover: false,
    );
  }

  Future<void> _openLogSessionDialog(
    BuildContext context,
    Book book, {
    int prefillMinutes = 20,
  }) async {
    final minsCtrl = TextEditingController(text: '$prefillMinutes');
    final endPageCtrl = TextEditingController(text: '${book.currentPage}');
    final noteCtrl = TextEditingController();
    var isListening = book.format == BookFormat.audiobook;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Registrar sesión de lectura'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sesión de escucha (audiolibro)'),
                  value: isListening,
                  onChanged: (v) => setModalState(() => isListening = v),
                ),
                TextField(
                  controller: minsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duración (min)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: endPageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Página alcanzada (antes: ${book.currentPage})',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nota breve (opcional)',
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
                final mins = int.tryParse(minsCtrl.text.trim()) ?? 0;
                final newPage =
                    int.tryParse(endPageCtrl.text.trim()) ?? book.currentPage;
                final pagesDelta = (newPage - book.currentPage).clamp(0, 99999);
                await widget.repository.logReadingSession(
                  bookId: book.id,
                  durationMinutes: mins,
                  pagesRead: pagesDelta,
                  newCurrentPage: newPage,
                  isListening: isListening,
                  note: noteCtrl.text.trim().isEmpty
                      ? null
                      : noteCtrl.text.trim(),
                );
                setState(() => _elapsedSeconds = 0);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar sesión'),
            ),
          ],
        ),
      ),
    );
    minsCtrl.dispose();
    endPageCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _openAddQuoteDialog(BuildContext context, Book book) async {
    final textCtrl = TextEditingController();
    final pageCtrl = TextEditingController();
    var kind = QuoteNoteKind.quote;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Añadir cita o nota'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<QuoteNoteKind>(
                segments: const [
                  ButtonSegment(
                    value: QuoteNoteKind.quote,
                    label: Text('Cita'),
                  ),
                  ButtonSegment(value: QuoteNoteKind.note, label: Text('Nota')),
                ],
                selected: {kind},
                onSelectionChanged: (s) => setModalState(() => kind = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Texto'),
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
                    bookId: book.id,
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

  Future<void> _openAddPurchaseDialog(BuildContext context, Book book) async {
    var kind = PurchaseKind.purchase;
    final priceCtrl = TextEditingController();
    final storeCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Registrar compra / préstamo / regalo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<PurchaseKind>(
                segments: const [
                  ButtonSegment(
                    value: PurchaseKind.purchase,
                    label: Text('Compra'),
                  ),
                  ButtonSegment(
                    value: PurchaseKind.loan,
                    label: Text('Préstamo'),
                  ),
                  ButtonSegment(
                    value: PurchaseKind.gift,
                    label: Text('Regalo'),
                  ),
                ],
                selected: {kind},
                onSelectionChanged: (s) => setModalState(() => kind = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio (opcional)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: storeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tienda o persona',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final now = DateTime.now().toUtc();
                await widget.repository.upsertPurchase(
                  PurchaseRecord(
                    id: const Uuid().v4(),
                    bookId: book.id,
                    kind: kind,
                    price: double.tryParse(priceCtrl.text.trim()),
                    storeOrPerson: storeCtrl.text.trim().isEmpty
                        ? null
                        : storeCtrl.text.trim(),
                    date: now,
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
    priceCtrl.dispose();
    storeCtrl.dispose();
  }

  Future<void> _openEditBookDialog(BuildContext context, Book book) async {
    final titleCtrl = TextEditingController(text: book.title);
    final authorsCtrl = TextEditingController(text: book.authors.join(', '));
    final pagesCtrl = TextEditingController(
      text: book.pageCount?.toString() ?? '',
    );
    final seriesCtrl = TextEditingController(text: book.seriesName ?? '');
    final isbnCtrl = TextEditingController(text: book.bestIsbn ?? '');
    final publisherCtrl = TextEditingController(text: book.publisher ?? '');
    final descCtrl = TextEditingController(text: book.description ?? '');
    var format = book.format;
    var lang = book.languageCode ?? 'es';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Editar detalles del libro'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Título'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: authorsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Autores (separados por coma)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pagesCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Páginas',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<BookFormat>(
                          initialValue: format,
                          decoration: const InputDecoration(
                            labelText: 'Formato',
                          ),
                          items: [
                            for (final f in BookFormat.values)
                              DropdownMenuItem(value: f, child: Text(f.label)),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => format = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: ReadlogCatalogs.languages.containsKey(lang)
                        ? lang
                        : 'es',
                    decoration: const InputDecoration(labelText: 'Idioma'),
                    items: [
                      for (final e in ReadlogCatalogs.languages.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => lang = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: seriesCtrl,
                    decoration: const InputDecoration(labelText: 'Serie'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: isbnCtrl,
                    decoration: const InputDecoration(labelText: 'ISBN'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: publisherCtrl,
                    decoration: const InputDecoration(labelText: 'Editorial'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final isbnClean = isbnCtrl.text.replaceAll(
                  RegExp(r'[^0-9Xx]'),
                  '',
                );
                await widget.repository.upsertBook(
                  book.copyWith(
                    title: titleCtrl.text.trim(),
                    authors: authorsCtrl.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList(),
                    pageCount: int.tryParse(pagesCtrl.text.trim()),
                    format: format,
                    languageCode: lang,
                    seriesName: seriesCtrl.text.trim().isEmpty
                        ? null
                        : seriesCtrl.text.trim(),
                    isbn13: isbnClean.length == 13 ? isbnClean : book.isbn13,
                    isbn10: isbnClean.length == 10 ? isbnClean : book.isbn10,
                    publisher: publisherCtrl.text.trim().isEmpty
                        ? null
                        : publisherCtrl.text.trim(),
                    description: descCtrl.text.trim().isEmpty
                        ? null
                        : descCtrl.text.trim(),
                  ),
                  cacheCover: false,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    authorsCtrl.dispose();
    pagesCtrl.dispose();
    seriesCtrl.dispose();
    isbnCtrl.dispose();
    publisherCtrl.dispose();
    descCtrl.dispose();
  }
}

class _BookInfoTab extends StatelessWidget {
  const _BookInfoTab({required this.book, required this.reads});

  final Book book;
  final List<BookRead> reads;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM/yyyy');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (book.description != null && book.description!.isNotEmpty) ...[
          Text('Descripción', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Text(book.description!),
          const SizedBox(height: 16),
        ],
        if (book.genres.isNotEmpty) ...[
          Text('Géneros', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [for (final g in book.genres) Chip(label: Text(g))],
          ),
          const SizedBox(height: 12),
        ],
        if (book.tags.isNotEmpty) ...[
          Text('Etiquetas', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final t in book.tags)
                Chip(
                  avatar: const Icon(Icons.label_outline, size: 15),
                  label: Text(t),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Formato'),
                trailing: Text(book.format.label),
              ),
              ListTile(
                title: const Text('Idioma'),
                trailing: Text(
                  ReadlogCatalogs.languageLabel(book.languageCode),
                ),
              ),
              if (book.bestIsbn != null)
                ListTile(
                  title: const Text('ISBN'),
                  trailing: Text(book.bestIsbn!),
                ),
              if (book.publisher != null)
                ListTile(
                  title: const Text('Editorial'),
                  trailing: Text(book.publisher!),
                ),
              if (book.publishedDate != null)
                ListTile(
                  title: const Text('Publicación'),
                  trailing: Text(book.publishedDate!),
                ),
              if (book.seriesName != null)
                ListTile(
                  title: const Text('Serie'),
                  trailing: Text(book.seriesName!),
                ),
              if (book.startedAt != null)
                ListTile(
                  title: const Text('Inicio de lectura'),
                  trailing: Text(df.format(book.startedAt!)),
                ),
              if (book.finishedAt != null)
                ListTile(
                  title: const Text('Finalización'),
                  trailing: Text(df.format(book.finishedAt!)),
                ),
            ],
          ),
        ),
        if (reads.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Lecturas y relecturas',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          for (final r in reads)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('#${r.readNumber}')),
                title: Text('Lectura ${r.readNumber}'),
                subtitle: Text(
                  [
                    if (r.startedAt != null)
                      'Inicio: ${df.format(r.startedAt!)}',
                    if (r.finishedAt != null)
                      'Fin: ${df.format(r.finishedAt!)}',
                  ].join(' · '),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _BookSessionsTab extends StatelessWidget {
  const _BookSessionsTab({required this.sessions, required this.onAdd});

  final List<ReadingSession> sessions;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return Center(
        child: FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Registrar primera sesión'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sessions.length,
      itemBuilder: (context, i) {
        final s = sessions[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              s.isListening
                  ? Icons.headphones_rounded
                  : Icons.menu_book_rounded,
            ),
            title: Text('${s.pagesRead} pág. · ${s.durationMinutes} min'),
            subtitle: Text(
              [
                DateFormat('dd/MM/yyyy HH:mm').format(s.startedAt.toLocal()),
                if (s.note != null) s.note!,
              ].join(' · '),
            ),
          ),
        );
      },
    );
  }
}

class _BookQuotesTab extends StatelessWidget {
  const _BookQuotesTab({
    required this.quotes,
    required this.onAdd,
    required this.onDelete,
  });

  final List<QuoteNote> quotes;
  final VoidCallback onAdd;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Añadir cita o nota'),
          ),
        ),
        const SizedBox(height: 8),
        if (quotes.isEmpty)
          const Center(child: Text('Sin citas ni notas para este libro.')),
        for (final q in quotes)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                q.kind == QuoteNoteKind.quote
                    ? Icons.format_quote_rounded
                    : Icons.sticky_note_2_outlined,
              ),
              title: Text(q.content),
              subtitle: q.pageNumber != null
                  ? Text('Página ${q.pageNumber}')
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onDelete(q.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _BookPurchasesTab extends StatelessWidget {
  const _BookPurchasesTab({required this.purchases, required this.onAdd});

  final List<PurchaseRecord> purchases;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Registrar compra / préstamo'),
          ),
        ),
        const SizedBox(height: 8),
        if (purchases.isEmpty)
          const Center(child: Text('Sin registros de compra o préstamo.')),
        for (final p in purchases)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(p.kind.label),
              subtitle: Text(
                [
                  if (p.storeOrPerson != null) p.storeOrPerson!,
                  DateFormat('dd/MM/yyyy').format(p.date),
                ].join(' · '),
              ),
              trailing: p.price != null
                  ? Text('${p.currency} ${p.price!.toStringAsFixed(0)}')
                  : null,
            ),
          ),
      ],
    );
  }
}
