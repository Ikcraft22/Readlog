import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/ebook_import_service.dart';
import '../../../data/services/ebook_service.dart';
import '../../../data/services/gutenberg_service.dart';
import '../../../data/services/spine_image_editor.dart';
import '../../../domain/models/book.dart';
import '../../../domain/use_cases/cover_color.dart';
import '../../../domain/models/reading_activity.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/book_cover_widget.dart';
import 'spine_image_editor_dialog.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({
    super.key,
    required this.repository,
    required this.bookId,
    this.autoStartTimer = false,
  });

  /// Inicia el temporizador al abrir (widget de temporizador).
  final bool autoStartTimer;

  final ReadlogRepository repository;
  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _showSpinePreview = false;

  // Temporizador de lectura en vivo
  final _timerSectionKey = GlobalKey();
  Timer? _timer;
  Timer? _highlightTimerReset;
  bool _timerRunning = false;
  bool _highlightTimer = false;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    if (widget.autoStartTimer) {
      _highlightTimer = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _timerSectionKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            alignment: 0.4,
          );
        }
      });
      _highlightTimerReset = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _highlightTimer = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _highlightTimerReset?.cancel();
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
            appBar: AppBar(title: Text(context.l10n.detail)),
            body: Center(child: Text(context.l10n.bookNotFound)),
          );
        }

        final book = repo.books[idx];
        final shelf = repo.shelfById(book.shelfId);
        final sessions = repo.sessions
            .where((s) => s.bookId == book.id)
            .toList();
        final quotes = repo.quotes.where((q) => q.bookId == book.id).toList();
        final bookmarks = repo.bookmarks
            .where((b) => b.bookId == book.id)
            .toList();
        final purchases = repo.purchases
            .where((p) => p.bookId == book.id)
            .toList();
        final reads = repo.bookReads.where((r) => r.bookId == book.id).toList()
          ..sort((a, b) => a.readNumber.compareTo(b.readNumber));

        return DefaultTabController(
          length: book.ebookPath != null ? 5 : 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(book.title, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  tooltip: book.isFavorite
                      ? context.l10n.removeFavorite
                      : context.l10n.markFavorite,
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
                  tooltip: book.isPrivate
                      ? context.l10n.privateBook
                      : context.l10n.visibleBook,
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
                    if (v == 'spine_camera') {
                      await _pickCustomSpine(book, takePhoto: true);
                    }
                    if (v == 'cover_photo') await _pickCustomCover(book);
                    if (v == 'read_ebook') {
                      context.push('/book/${book.id}/read');
                    }
                    if (v == 'read_pdf') {
                      context.push('/book/${book.id}/read-pdf');
                    }
                    if (v == 'add_ebook') await _showAddEbookSheet(book);
                    if (v == 'remove_ebook') await _removeEbook(book);
                    if (v == 'remove_pdf') await _removePdf(book);
                    if (v == 'delete') {
                      await repo.deleteBooks([book.id]);
                      if (context.mounted) context.pop();
                    }
                  },
                  itemBuilder: (menuContext) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(menuContext.l10n.editBookDetails),
                    ),
                    PopupMenuItem(
                      value: 'reread',
                      child: Text(menuContext.l10n.startReread),
                    ),
                    PopupMenuItem(
                      value: 'cover_photo',
                      child: Text(menuContext.l10n.changeCover),
                    ),
                    PopupMenuItem(
                      value: 'spine_photo',
                      child: Text(menuContext.l10n.customSpine),
                    ),
                    if (!kIsWeb && Platform.isAndroid)
                      PopupMenuItem(
                        value: 'spine_camera',
                        child: Text(menuContext.l10n.takeSpinePhoto),
                      ),
                    if (book.ebookPath != null) ...[
                      PopupMenuItem(
                        value: 'read_ebook',
                        child: Text(menuContext.l10n.gutenbergRead),
                      ),
                      PopupMenuItem(
                        value: 'remove_ebook',
                        child: Text(menuContext.l10n.ebookRemoveEbook),
                      ),
                    ],
                    if (book.pdfPath != null) ...[
                      PopupMenuItem(
                        value: 'read_pdf',
                        child: Text(menuContext.l10n.ebookReadPdf),
                      ),
                      PopupMenuItem(
                        value: 'remove_pdf',
                        child: Text(menuContext.l10n.ebookRemovePdf),
                      ),
                    ],
                    if (book.ebookPath == null || book.pdfPath == null)
                      PopupMenuItem(
                        value: 'add_ebook',
                        child: Text(menuContext.l10n.ebookAddDocument),
                      ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        menuContext.l10n.deleteBook,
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
                                        ? context.l10n.viewCover
                                        : context.l10n.view3dSpine,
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
                                    decoration: InputDecoration(
                                      labelText: context.l10n.shelf,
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
                                          ? context.l10n.readingProgress(
                                              book.currentPage,
                                              book.pageCount!,
                                              book.progressPercent,
                                            )
                                          : context.l10n.currentPage(
                                              book.currentPage,
                                            ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          _openLogSessionDialog(context, book),
                                      child: Text(context.l10n.logReading),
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
                                AnimatedContainer(
                                  key: _timerSectionKey,
                                  duration: const Duration(milliseconds: 350),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _highlightTimer
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                    boxShadow: _highlightTimer
                                        ? [
                                            BoxShadow(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 12,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : const [],
                                  ),
                                  child: Row(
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
                                        _timerRunning
                                            ? context.l10n.pause
                                            : context.l10n.start,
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
                                        child: Text(context.l10n.save),
                                      ),
                                    ],
                                  ],
                                ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: TabBar(
                    isScrollable: true,
                    tabs: [
                      Tab(text: context.l10n.bookInfoTab),
                      Tab(text: context.l10n.sessionsTab),
                      Tab(text: context.l10n.quotesAndNotes),
                      if (book.ebookPath != null)
                        Tab(text: context.l10n.ebookBookmarks),
                      Tab(text: context.l10n.purchasesLoansTab),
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
                  if (book.ebookPath != null)
                    _BookBookmarksTab(
                      bookmarks: bookmarks,
                      bookId: book.id,
                      onDelete: repo.deleteBookmark,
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
      extractedColor = await compute(dominantCoverColor, bytes);
    }
    await widget.repository.upsertBook(
      book.copyWith(
        localCoverPath: saved,
        spineColorHex: extractedColor ?? book.spineColorHex,
      ),
      cacheCover: false,
    );
  }

  Future<void> _pickCustomSpine(Book book, {bool takePhoto = false}) async {
    final sourceBytes = await _chooseSpineImage(takePhoto: takePhoto);
    if (sourceBytes == null || !mounted) return;

    final editedBytes = await showDialog<Uint8List>(
      context: context,
      builder: (_) => SpineImageEditorDialog(sourceBytes: sourceBytes),
    );
    if (editedBytes == null || !mounted) return;

    try {
      final saved = await widget.repository.coverService.persistSpineImageBytes(
        editedBytes,
        book.id,
      );
      final extractedColor = SpineImageEditor.averageColor(editedBytes);
      await widget.repository.upsertBook(
        book.copyWith(localSpinePath: saved, spineColorHex: extractedColor),
        cacheCover: false,
      );
    } on FileSystemException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.spineImagePickFailed)),
        );
      }
    }
  }

  Future<Uint8List?> _chooseSpineImage({required bool takePhoto}) async {
    try {
      if (takePhoto) {
        final photo = await ImagePicker().pickImage(
          source: ImageSource.camera,
          maxWidth: 2600,
          maxHeight: 2600,
          imageQuality: 95,
        );
        if (photo == null) return null;
        return await photo.readAsBytes();
      }

      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return null;
      final selected = files.single;
      if (selected.path case final path?) return await File(path).readAsBytes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.spineImagePickFailed)),
        );
      }
      return null;
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.spineImagePickFailed)),
        );
      }
      return null;
    } on FileSystemException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.spineImagePickFailed)),
        );
      }
      return null;
    }
  }

  Future<void> _openLogSessionDialog(
    BuildContext context,
    Book book, {
    int prefillMinutes = 20,
  }) async {
    var durationText = '$prefillMinutes';
    var endPageText = '${book.currentPage}';
    var chaptersReadText = '';
    var noteText = '';
    var isListening = book.format == BookFormat.audiobook;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(ctx.l10n.readingSessionTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.l10n.audiobookSession),
                  value: isListening,
                  onChanged: (v) => setModalState(() => isListening = v),
                ),
                TextFormField(
                  initialValue: durationText,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ctx.l10n.durationMinutes,
                  ),
                  onChanged: (value) => durationText = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: endPageText,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ctx.l10n.pageReached(book.currentPage),
                  ),
                  onChanged: (value) => endPageText = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: chaptersReadText,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ctx.l10n.chaptersReadOptional,
                  ),
                  onChanged: (value) => chaptersReadText = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: noteText,
                  decoration: InputDecoration(
                    labelText: ctx.l10n.shortNoteOptional,
                  ),
                  onChanged: (value) => noteText = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final mins = int.tryParse(durationText.trim()) ?? 0;
                final newPage =
                    int.tryParse(endPageText.trim()) ?? book.currentPage;
                final pagesDelta = (newPage - book.currentPage).clamp(0, 99999);
                final cleanChaptersRead = chaptersReadText.trim();
                final chaptersRead = cleanChaptersRead.isEmpty
                    ? 0
                    : int.tryParse(cleanChaptersRead);
                if (chaptersRead == null || chaptersRead < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ctx.l10n.chaptersReadMustBeNonNegative),
                    ),
                  );
                  return;
                }
                await widget.repository.logReadingSession(
                  bookId: book.id,
                  durationMinutes: mins,
                  pagesRead: pagesDelta,
                  chaptersRead: chaptersRead,
                  newCurrentPage: newPage,
                  isListening: isListening,
                  note: noteText.trim().isEmpty ? null : noteText.trim(),
                );
                setState(() => _elapsedSeconds = 0);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(ctx.l10n.saveSession),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAddQuoteDialog(BuildContext context, Book book) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _AddQuoteDialog(repository: widget.repository, book: book),
    );
  }

  Future<void> _openAddPurchaseDialog(BuildContext context, Book book) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _AddPurchaseDialog(repository: widget.repository, book: book),
    );
  }

  EbookImportService _ebookImporter() => EbookImportService(
    gutenberg: GutenbergService(),
    ebooks: EbookService(),
    repository: widget.repository,
  );

  Future<void> _showAddEbookSheet(Book book) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: Text(l10n.ebookAddDocument),
              subtitle: Text(l10n.ebookPickDocument),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickDocument(book);
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(l10n.freeLibrariesTitle),
              subtitle: Text(l10n.freeLibrariesOptionSubtitle),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push('/add-book/gutenberg?attach=${book.id}');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDocument(Book book) async {
    final l10n = context.l10n;
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['epub', 'pdf'],
    );
    if (files.isEmpty || !mounted) return;
    final path = files.single.path;
    if (path == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cannotAccessSelectedFile)));
      return;
    }
    final isPdf = path.toLowerCase().endsWith('.pdf');
    final Uint8List bytes;
    try {
      bytes = await File(path).readAsBytes();
      if (isPdf) {
        // Validación temprana: un archivo que no es PDF no se adjunta.
        await _ebookImporter().pdfs.pageCount(bytes);
      } else {
        await EbookService().parseEpub(bytes);
      }
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPdf ? l10n.ebookInvalidPdf : l10n.ebookInvalidEpub),
        ),
      );
      return;
    }
    try {
      if (isPdf) {
        final pages = await _ebookImporter().pdfs.pageCount(bytes);
        await _ebookImporter().attachPdf(book, bytes, pageCount: pages);
      } else {
        await _ebookImporter().attachEpub(book, bytes);
      }
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPdf ? l10n.ebookInvalidPdf : l10n.ebookInvalidEpub),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isPdf ? l10n.ebookPdfAttached : l10n.ebookEpubAttached),
      ),
    );
  }

  Future<void> _removePdf(Book book) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.ebookRemovePdf),
        content: Text(book.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _ebookImporter().detachPdf(book);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.ebookPdfRemoved)));
  }

  Future<void> _removeEbook(Book book) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.ebookRemoveEbook),
        content: Text(book.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _ebookImporter().detachEpub(book);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.ebookEpubRemoved)));
  }

  Future<void> _openEditBookDialog(BuildContext context, Book book) async {
    var title = book.title;
    var authors = book.authors.join(', ');
    var pageCount = book.pageCount?.toString() ?? '';
    var chaptersTotalText = book.chaptersTotal?.toString() ?? '';
    var seriesName = book.seriesName ?? '';
    var isbn = book.bestIsbn ?? '';
    var publisher = book.publisher ?? '';
    var description = book.description ?? '';
    var review = book.review ?? '';
    var format = book.format;
    var lang = book.languageCode ?? 'es';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(ctx.l10n.editBookDetails),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: InputDecoration(labelText: ctx.l10n.title),
                    onChanged: (value) => title = value,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: authors,
                    decoration: InputDecoration(
                      labelText: ctx.l10n.authorsSeparatedByComma,
                    ),
                    onChanged: (value) => authors = value,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: pageCount,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: ctx.l10n.pages,
                          ),
                          onChanged: (value) => pageCount = value,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<BookFormat>(
                          initialValue: format,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: ctx.l10n.format,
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
                  TextFormField(
                    initialValue: chaptersTotalText,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: ctx.l10n.chaptersTotalOptional,
                    ),
                    onChanged: (value) => chaptersTotalText = value,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: ReadlogCatalogs.languages.containsKey(lang)
                        ? lang
                        : 'es',
                    decoration: InputDecoration(labelText: ctx.l10n.language),
                    items: [
                      for (final e in ReadlogCatalogs.languages.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => lang = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: seriesName,
                    decoration: InputDecoration(
                      labelText: ctx.l10n.seriesNameLabel,
                    ),
                    onChanged: (value) => seriesName = value,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: isbn,
                    decoration: InputDecoration(labelText: ctx.l10n.isbn),
                    onChanged: (value) => isbn = value,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: publisher,
                    decoration: InputDecoration(labelText: ctx.l10n.publisher),
                    onChanged: (value) => publisher = value,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: description,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: ctx.l10n.description,
                    ),
                    onChanged: (value) => description = value,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: review,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: ctx.l10n.personalReview,
                    ),
                    onChanged: (value) => review = value,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final isbnClean = isbn.replaceAll(RegExp(r'[^0-9Xx]'), '');
                final chaptersTotal = int.tryParse(chaptersTotalText.trim());
                if (chaptersTotalText.trim().isNotEmpty &&
                    (chaptersTotal == null || chaptersTotal <= 0)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ctx.l10n.chapterCountMustBePositive),
                    ),
                  );
                  return;
                }
                final reviewText = review.trim();
                final updatedBook = book.copyWith(
                  title: title.trim(),
                  authors: authors
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  pageCount: int.tryParse(pageCount.trim()),
                  chaptersTotal: chaptersTotal != null && chaptersTotal > 0
                      ? chaptersTotal
                      : null,
                  clearChaptersTotal: chaptersTotal == null,
                  format: format,
                  languageCode: lang,
                  seriesName: seriesName.trim().isEmpty
                      ? null
                      : seriesName.trim(),
                  isbn13: isbnClean.length == 13 ? isbnClean : book.isbn13,
                  isbn10: isbnClean.length == 10 ? isbnClean : book.isbn10,
                  publisher: publisher.trim().isEmpty ? null : publisher.trim(),
                  description: description.trim().isEmpty
                      ? null
                      : description.trim(),
                  review: reviewText.isEmpty ? null : reviewText,
                  clearReview: reviewText.isEmpty,
                );
                await widget.repository.upsertBook(
                  updatedBook,
                  cacheCover: false,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(ctx.l10n.saveChanges),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddQuoteDialog extends StatefulWidget {
  const _AddQuoteDialog({required this.repository, required this.book});

  final ReadlogRepository repository;
  final Book book;

  @override
  State<_AddQuoteDialog> createState() => _AddQuoteDialogState();
}

class _AddQuoteDialogState extends State<_AddQuoteDialog> {
  final _textCtrl = TextEditingController();
  final _pageCtrl = TextEditingController();
  QuoteNoteKind _kind = QuoteNoteKind.quote;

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
        bookId: widget.book.id,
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
      title: Text(context.l10n.addQuoteOrNote),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<QuoteNoteKind>(
            segments: [
              ButtonSegment(
                value: QuoteNoteKind.quote,
                label: Text(context.l10n.quote),
              ),
              ButtonSegment(
                value: QuoteNoteKind.note,
                label: Text(context.l10n.note),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _textCtrl,
            maxLines: 3,
            decoration: InputDecoration(labelText: context.l10n.text),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _pageCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.l10n.optionalPage),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(context.l10n.save)),
      ],
    );
  }
}

class _AddPurchaseDialog extends StatefulWidget {
  const _AddPurchaseDialog({required this.repository, required this.book});

  final ReadlogRepository repository;
  final Book book;

  @override
  State<_AddPurchaseDialog> createState() => _AddPurchaseDialogState();
}

class _AddPurchaseDialogState extends State<_AddPurchaseDialog> {
  final _priceCtrl = TextEditingController();
  final _storeCtrl = TextEditingController();
  PurchaseKind _kind = PurchaseKind.purchase;

  @override
  void dispose() {
    _priceCtrl.dispose();
    _storeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final now = DateTime.now().toUtc();
    await widget.repository.upsertPurchase(
      PurchaseRecord(
        id: const Uuid().v4(),
        bookId: widget.book.id,
        kind: _kind,
        price: double.tryParse(_priceCtrl.text.trim()),
        storeOrPerson: _storeCtrl.text.trim().isEmpty
            ? null
            : _storeCtrl.text.trim(),
        date: now,
        updatedAt: now,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.purchaseLoanGiftTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<PurchaseKind>(
            segments: [
              ButtonSegment(
                value: PurchaseKind.purchase,
                label: Text(context.l10n.purchase),
              ),
              ButtonSegment(
                value: PurchaseKind.loan,
                label: Text(context.l10n.loan),
              ),
              ButtonSegment(
                value: PurchaseKind.gift,
                label: Text(context.l10n.gift),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.l10n.priceOptional),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _storeCtrl,
            decoration: InputDecoration(labelText: context.l10n.storeOrPerson),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(context.l10n.save)),
      ],
    );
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
          Text(
            context.l10n.description,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(book.description!),
          const SizedBox(height: 16),
        ],
        if (book.review != null && book.review!.isNotEmpty) ...[
          Text(
            context.l10n.personalReview,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(book.review!),
          const SizedBox(height: 16),
        ],
        if (book.chaptersTotal != null) ...[
          Text(
            context.l10n.chaptersTotalCount(book.chaptersTotal!),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
        ],
        if (book.genres.isNotEmpty) ...[
          Text(
            context.l10n.genres,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [for (final g in book.genres) Chip(label: Text(g))],
          ),
          const SizedBox(height: 12),
        ],
        if (book.tags.isNotEmpty) ...[
          Text(
            context.l10n.tags,
            style: Theme.of(context).textTheme.titleSmall,
          ),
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
                title: Text(context.l10n.format),
                trailing: Text(book.format.label),
              ),
              ListTile(
                title: Text(context.l10n.language),
                trailing: Text(
                  ReadlogCatalogs.languageLabel(book.languageCode),
                ),
              ),
              if (book.bestIsbn != null)
                ListTile(
                  title: Text(context.l10n.isbn),
                  trailing: Text(book.bestIsbn!),
                ),
              if (book.publisher != null)
                ListTile(
                  title: Text(context.l10n.publisher),
                  trailing: Text(book.publisher!),
                ),
              if (book.publishedDate != null)
                ListTile(
                  title: Text(context.l10n.publication),
                  trailing: Text(book.publishedDate!),
                ),
              if (book.seriesName != null)
                ListTile(
                  title: Text(context.l10n.seriesNameLabel),
                  trailing: Text(book.seriesName!),
                ),
              if (book.startedAt != null)
                ListTile(
                  title: Text(context.l10n.readingStart),
                  trailing: Text(df.format(book.startedAt!)),
                ),
              if (book.finishedAt != null)
                ListTile(
                  title: Text(context.l10n.readingFinish),
                  trailing: Text(df.format(book.finishedAt!)),
                ),
            ],
          ),
        ),
        if (reads.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.readingHistory,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          for (final r in reads)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('#${r.readNumber}')),
                title: Text(context.l10n.readNumber(r.readNumber)),
                subtitle: Text(
                  [
                    if (r.startedAt != null)
                      context.l10n.readStartedAt(df.format(r.startedAt!)),
                    if (r.finishedAt != null)
                      context.l10n.readFinishedAt(df.format(r.finishedAt!)),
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
          label: Text(context.l10n.firstReadingSession),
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
            title: Text(
              context.l10n.readingSessionSummary(
                s.pagesRead,
                s.durationMinutes,
              ),
            ),
            subtitle: Text(
              [
                DateFormat('dd/MM/yyyy HH:mm').format(s.startedAt.toLocal()),
                if (s.chaptersRead > 0)
                  context.l10n.chapterCount(s.chaptersRead),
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
            label: Text(context.l10n.addQuoteOrNote),
          ),
        ),
        const SizedBox(height: 8),
        if (quotes.isEmpty) Center(child: Text(context.l10n.noBookQuotes)),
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
              subtitle: q.chapterIndex != null
                  ? Text(context.l10n.ebookChapterNumber(q.chapterIndex! + 1))
                  : q.pageNumber != null
                  ? Text(context.l10n.pageNumberFull(q.pageNumber!))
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

class _BookBookmarksTab extends StatelessWidget {
  const _BookBookmarksTab({
    required this.bookmarks,
    required this.bookId,
    required this.onDelete,
  });

  final List<EbookBookmark> bookmarks;
  final String bookId;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (bookmarks.isEmpty) Center(child: Text(context.l10n.noBookmarksYet)),
        for (final b in bookmarks)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.bookmark_outline),
              title: Text(context.l10n.ebookChapterNumber(b.chapterIndex + 1)),
              subtitle: Text('${(b.scrollFraction * 100).round()} %'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onDelete(b.id),
              ),
              onTap: () => context.push(
                '/book/$bookId/read'
                '?chapter=${b.chapterIndex}&scroll=${b.scrollFraction}',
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
            label: Text(context.l10n.registerPurchaseLoan),
          ),
        ),
        const SizedBox(height: 8),
        if (purchases.isEmpty)
          Center(child: Text(context.l10n.noBookPurchases)),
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
