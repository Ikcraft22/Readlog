import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../l10n/context_localizations.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Lector de PDFs: render con `pdfrx` (pdfium), posición = página actual
/// (`currentPage`/`pageCount`, igual que la lectura física) y sesión de
/// lectura con páginas visitadas.
class PdfReaderScreen extends StatefulWidget {
  const PdfReaderScreen({
    super.key,
    required this.repository,
    required this.bookId,
  });

  final ReadlogRepository repository;
  final String bookId;

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  final _controller = PdfViewerController();

  Book? _book;
  bool _loading = true;
  String? _error;

  int _pageNumber = 1;
  int _pageCount = 0;
  final _visitedPages = <int>{};

  Timer? _saveDebounce;
  final _stopwatch = Stopwatch()..start();
  late final DateTime _sessionStart;

  @override
  void initState() {
    super.initState();
    _sessionStart = DateTime.now().toUtc();
    _controller.addListener(_onControllerChanged);
    // Tras el primer frame: context.l10n necesita los inherited widgets.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Book? _findBook() {
    for (final book in widget.repository.books) {
      if (book.id == widget.bookId) return book;
    }
    return null;
  }

  Future<void> _load() async {
    final book = _findBook();
    final l10n = context.l10n;
    if (book == null || book.pdfPath == null || book.pdfPath!.isEmpty) {
      setState(() {
        _loading = false;
        _error = l10n.pdfNoFile;
      });
      return;
    }
    if (kIsWeb) {
      setState(() {
        _loading = false;
        _error = l10n.pdfLoadError;
      });
      return;
    }
    setState(() {
      _book = book;
      _loading = false;
      _pageNumber = book.currentPage.clamp(1, 1 << 30);
      _visitedPages.add(_pageNumber);
    });
  }

  void _onControllerChanged() {
    if (!mounted || !_controller.isReady) return;
    final page = _controller.pageNumber;
    if (page == null || page == _pageNumber) return;
    setState(() {
      _pageNumber = page;
      _visitedPages.add(page);
      _pageCount = _controller.pageCount;
    });
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 1), _savePosition);
  }

  Future<void> _savePosition() async {
    final book = _book;
    if (book == null) return;
    try {
      final updated = await widget.repository.upsertBook(
        book.copyWith(
          currentPage: _pageNumber,
          pageCount: _pageCount > 0 ? _pageCount : null,
        ),
        cacheCover: false,
      );
      _book = updated;
    } on Object {
      // Un fallo de guardado no debe romper la lectura.
    }
  }

  Future<void> _onClose(Duration elapsed) async {
    _saveDebounce?.cancel();
    try {
      final minutes = elapsed.inMinutes;
      final pagesRead = _visitedPages.length;
      if (minutes >= 1 && pagesRead > 0) {
        await widget.repository.logReadingSession(
          bookId: widget.bookId,
          durationMinutes: minutes,
          pagesRead: pagesRead,
          newCurrentPage: _pageNumber,
          startedAt: _sessionStart,
        );
      }
      await _savePosition();
    } on Object {
      // Salir del lector nunca debe fallar por un error de guardado.
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    final elapsed = _stopwatch.elapsed;
    unawaited(_onClose(elapsed));
    _controller.removeListener(_onControllerChanged);
    _saveDebounce?.cancel();
    super.dispose();
  }

  Future<void> _goToPage(int page) async {
    if (page < 1 || (_pageCount > 0 && page > _pageCount)) return;
    await _controller.goToPage(pageNumber: page);
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          book?.title ?? '',
          style: const TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            )
          : book == null
          ? const SizedBox.shrink()
          : Column(
              children: [
                Expanded(
                  child: PdfViewer.file(
                    book.pdfPath!,
                    controller: _controller,
                    initialPageNumber: _pageNumber,
                    params: PdfViewerParams(
                      backgroundColor: Theme.of(context).brightness ==
                              Brightness.dark
                          ? const Color(0xFF141210)
                          : const Color(0xFFE8E4DA),
                    ),
                  ),
                ),
                _buildBottomBar(context.l10n),
              ],
            ),
    );
  }

  Widget _buildBottomBar(AppLocalizations l10n) {
    final total = _pageCount > 0 ? _pageCount : null;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _pageNumber > 1 ? () => _goToPage(_pageNumber - 1) : null,
          ),
          Expanded(
            child: Text(
              total != null
                  ? l10n.pdfPageOf(_pageNumber, total)
                  : l10n.pdfPageOf(_pageNumber, _pageNumber),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: total == null || _pageNumber < total
                ? () => _goToPage(_pageNumber + 1)
                : null,
          ),
        ],
      ),
    );
  }
}
