import 'dart:async';
import 'dart:convert';

import 'package:epub_pro/epub_pro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/ebook_service.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/ebook_reader_prefs.dart';
import '../../../domain/models/reading_activity.dart';
import '../../../l10n/context_localizations.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Lector de ebooks: capítulos del EPUB con `epub_pro`, render HTML con
/// `flutter_widget_from_html_core`, posición capítulo + scroll y sesiones
/// de lectura igual que en la lectura física.
class EbookReaderScreen extends StatefulWidget {
  const EbookReaderScreen({
    super.key,
    required this.repository,
    required this.bookId,
    this.ebookService,
    this.initialChapterIndex,
    this.initialScrollFraction,
  });

  final ReadlogRepository repository;
  final String bookId;

  /// Posición de salto (por ejemplo desde un marcador de la ficha).
  final int? initialChapterIndex;
  final double? initialScrollFraction;

  /// Inyectable en pruebas.
  final EbookService? ebookService;

  @override
  State<EbookReaderScreen> createState() => _EbookReaderScreenState();
}

class _EbookReaderScreenState extends State<EbookReaderScreen> {
  late final EbookService _ebookService = widget.ebookService ?? EbookService();

  Book? _book;
  List<EpubChapter> _chapters = const [];
  int _index = 0;
  bool _loading = true;
  String? _error;

  final _scrollController = ScrollController();
  final _fractionNotifier = ValueNotifier<double>(0);
  final _scrollFractions = <int, double>{};

  EbookReaderPrefs _prefs = const EbookReaderPrefs(
    fontScale: 1,
    lineHeight: 1.5,
    theme: 'sepia',
  );
  bool _customPrefs = false;

  final _stopwatch = Stopwatch()..start();
  late final DateTime _sessionStart;
  final _visitedChapters = <int>{};

  @override
  void initState() {
    super.initState();
    _sessionStart = DateTime.now().toUtc();
    _scrollController.addListener(_onScroll);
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
    if (book == null || book.ebookPath == null || book.ebookPath!.isEmpty) {
      setState(() {
        _loading = false;
        _error = l10n.ebookNoEpub;
      });
      return;
    }
    if (kIsWeb) {
      setState(() {
        _loading = false;
        _error = l10n.ebookLoadError;
      });
      return;
    }
    try {
      final bytes = await _ebookService.loadEpub(book.ebookPath!);
      final epub = await _ebookService.parseEpub(bytes);
      final chapters = EbookService.flattenChapters(epub);
      if (chapters.isEmpty) throw const FormatException('sin capítulos');

      final savedIndex =
          widget.initialChapterIndex ?? book.ebookChapterIndex ?? 0;
      final index = savedIndex.clamp(0, chapters.length - 1);
      final prefs = EbookReaderPrefs.fromJsonString(book.ebookReaderPrefsJson);
      final scrollFraction =
          widget.initialScrollFraction ?? book.ebookScrollFraction;

      setState(() {
        _book = book;
        _chapters = chapters;
        _index = index;
        _prefs = prefs ?? _prefsFromSettings();
        _customPrefs = prefs != null;
        _visitedChapters.add(index);
        _scrollFractions[index] = scrollFraction;
        _fractionNotifier.value = scrollFraction;
        _loading = false;
      });
      _restoreScroll(scrollFraction);
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = l10n.ebookLoadError;
      });
    }
  }

  EbookReaderPrefs _prefsFromSettings() {
    final s = widget.repository.settings;
    return EbookReaderPrefs(
      fontScale: s.ebookFontScale,
      lineHeight: s.ebookLineHeight,
      theme: s.ebookTheme,
    );
  }

  void _restoreScroll(double fraction) {
    if (fraction <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final extent = _scrollController.position.maxScrollExtent;
      if (extent <= 0) return;
      _scrollController.jumpTo((extent * fraction).clamp(0.0, extent));
    });
  }

  double _currentScrollFraction() {
    if (!_scrollController.hasClients) return 0;
    final position = _scrollController.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return 0;
    }
    return (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);
  }

  void _onScroll() {
    final fraction = _currentScrollFraction();
    _scrollFractions[_index] = fraction;
    _fractionNotifier.value = fraction;
  }

  Future<void> _savePosition() async {
    final book = _book;
    if (book == null) return;
    final updated = await widget.repository.upsertBook(
      book.copyWith(
        ebookChapterIndex: _index,
        ebookPositionCfi: jsonEncode({'scroll': _currentScrollFraction()}),
      ),
      cacheCover: false,
    );
    _book = updated;
  }

  Future<void> _goToChapter(int index) async {
    if (index == _index || index < 0 || index >= _chapters.length) return;
    await _savePosition();
    if (!mounted) return;
    setState(() {
      _index = index;
      _visitedChapters.add(index);
      _fractionNotifier.value = _scrollFractions[index] ?? 0;
    });
    final fraction = _scrollFractions[index] ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final extent = _scrollController.position.maxScrollExtent;
      if (extent <= 0) return;
      _scrollController.jumpTo((extent * fraction).clamp(0.0, extent));
    });
  }

  Future<void> _onClose(Duration elapsed) async {
    try {
      final minutes = elapsed.inMinutes;
      if (minutes >= 1 && _book != null) {
        await widget.repository.logReadingSession(
          bookId: widget.bookId,
          durationMinutes: minutes,
          pagesRead: 0,
          chaptersRead: _visitedChapters.length,
          startedAt: _sessionStart,
        );
      }
      await _savePosition();
    } on Object {
      // Salir del lector nunca debe fallar por un error de guardado.
    }
  }

  List<EbookBookmark> get _bookBookmarks => widget.repository.bookmarks
      .where((b) => b.bookId == widget.bookId)
      .toList();

  EbookBookmark? get _currentBookmark {
    for (final b in _bookBookmarks) {
      if (b.chapterIndex == _index) return b;
    }
    return null;
  }

  Future<void> _toggleBookmark() async {
    final book = _book;
    if (book == null) return;
    final existing = _currentBookmark;
    if (existing != null) {
      await widget.repository.deleteBookmark(existing.id);
    } else {
      final now = DateTime.now().toUtc();
      await widget.repository.upsertBookmark(
        EbookBookmark(
          id: const Uuid().v4(),
          bookId: book.id,
          chapterIndex: _index,
          scrollFraction: _currentScrollFraction(),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    if (mounted) setState(() {});
  }

  /// Cita/nota desde el lector: el texto se toma del portapapeles tras
  /// copiarlo con la selección del capítulo (SelectionArea).
  Future<void> _saveQuote() async {
    final book = _book;
    if (book == null) return;
    final l10n = context.l10n;
    var text = '';
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } on Object {
      text = '';
    }
    text = text.trim();
    if (text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.ebookQuoteCopyFirst)));
      return;
    }

    QuoteNoteKind kind = QuoteNoteKind.quote;
    final controller = TextEditingController(text: text);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.addQuoteOrNote),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<QuoteNoteKind>(
                segments: [
                  ButtonSegment(
                    value: QuoteNoteKind.quote,
                    label: Text(l10n.quote),
                  ),
                  ButtonSegment(
                    value: QuoteNoteKind.note,
                    label: Text(l10n.note),
                  ),
                ],
                selected: {kind},
                onSelectionChanged: (s) => setDialogState(() => kind = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: InputDecoration(labelText: l10n.text),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final content = controller.text.trim();
    controller.dispose();
    if (saved != true || content.isEmpty || !mounted) return;

    final now = DateTime.now().toUtc();
    await widget.repository.upsertQuoteNote(
      QuoteNote(
        id: const Uuid().v4(),
        bookId: book.id,
        content: content,
        chapterIndex: _index,
        kind: kind,
        createdAt: now,
        updatedAt: now,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.quoteSaved)));
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    final elapsed = _stopwatch.elapsed;
    unawaited(_onClose(elapsed));
    _scrollController.dispose();
    _fractionNotifier.dispose();
    super.dispose();
  }

  Future<void> _openSettings() async {
    var fontScale = _prefs.fontScale;
    var lineHeight = _prefs.lineHeight;
    var theme = _prefs.theme;
    final l10n = context.l10n;

    // La hoja devuelve EbookReaderPrefs para aplicar, 'global' para volver a
    // los ajustes globales y null para cancelar.
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ebookReaderSettings,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Text('${l10n.ebookFontSize}: ${(fontScale * 100).round()}%'),
                Slider(
                  value: fontScale.clamp(
                    EbookReaderPrefs.minFontScale,
                    EbookReaderPrefs.maxFontScale,
                  ),
                  min: EbookReaderPrefs.minFontScale,
                  max: EbookReaderPrefs.maxFontScale,
                  divisions: 24,
                  onChanged: (value) => setSheetState(() => fontScale = value),
                ),
                Text('${l10n.ebookLineHeight}: ${(lineHeight * 100).round()}%'),
                Slider(
                  value: lineHeight.clamp(
                    EbookReaderPrefs.minLineHeight,
                    EbookReaderPrefs.maxLineHeight,
                  ),
                  min: EbookReaderPrefs.minLineHeight,
                  max: EbookReaderPrefs.maxLineHeight,
                  divisions: 20,
                  onChanged: (value) => setSheetState(() => lineHeight = value),
                ),
                Text(l10n.ebookTheme),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'light',
                      label: Text(l10n.ebookThemeLight),
                    ),
                    ButtonSegment(
                      value: 'sepia',
                      label: Text(l10n.ebookThemeSepia),
                    ),
                    ButtonSegment(
                      value: 'dark',
                      label: Text(l10n.ebookThemeDark),
                    ),
                  ],
                  selected: {theme},
                  onSelectionChanged: (values) =>
                      setSheetState(() => theme = values.first),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (_customPrefs)
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext, 'global'),
                        child: Text(l10n.ebookUseGlobalSettings),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        final settings = widget.repository.settings;
                        unawaited(
                          widget.repository.updateSettings(
                            settings.copyWith(
                              ebookFontScale: fontScale,
                              ebookLineHeight: lineHeight,
                              ebookTheme: theme,
                            ),
                          ),
                        );
                        Navigator.pop(sheetContext, null);
                      },
                      child: Text(l10n.ebookSaveAsDefaults),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        sheetContext,
                        EbookReaderPrefs(
                          fontScale: fontScale,
                          lineHeight: lineHeight,
                          theme: theme,
                        ),
                      ),
                      child: Text(l10n.done),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == 'global') {
      await _useGlobalPrefs();
      return;
    }
    if (result is! EbookReaderPrefs) return;
    await _applyPrefs(result);
  }

  Future<void> _applyPrefs(EbookReaderPrefs prefs) async {
    setState(() {
      _prefs = prefs;
      _customPrefs = true;
    });
    final book = _book;
    if (book == null) return;
    final updated = await widget.repository.upsertBook(
      book.copyWith(ebookReaderPrefsJson: prefs.toJsonString()),
      cacheCover: false,
    );
    _book = updated;
  }

  Future<void> _useGlobalPrefs() async {
    setState(() {
      _prefs = _prefsFromSettings();
      _customPrefs = false;
    });
    final book = _book;
    if (book == null) return;
    final updated = await widget.repository.upsertBook(
      book.copyWith(clearEbookReaderPrefsJson: true),
      cacheCover: false,
    );
    _book = updated;
  }

  ({Color background, Color foreground}) _themeColors() =>
      switch (_prefs.theme) {
        'light' => (
          background: const Color(0xFFFBF8F1),
          foreground: const Color(0xFF2B2B2B),
        ),
        'dark' => (
          background: const Color(0xFF1D1B18),
          foreground: const Color(0xFFD9D4C7),
        ),
        _ => (
          background: const Color(0xFFF3EAD3),
          foreground: const Color(0xFF4A3B2A),
        ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = _themeColors();
    final l10n = context.l10n;
    final book = _book;
    final chapter = _chapters.isEmpty ? null : _chapters[_index];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.foreground,
        title: Text(
          book?.title ?? '',
          style: const TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: l10n.ebookQuote,
            icon: const Icon(Icons.format_quote_outlined),
            onPressed: _chapters.isEmpty ? null : _saveQuote,
          ),
          IconButton(
            tooltip: _currentBookmark != null
                ? l10n.ebookBookmarkRemove
                : l10n.ebookBookmarkAdd,
            icon: Icon(
              _currentBookmark != null ? Icons.bookmark : Icons.bookmark_border,
            ),
            onPressed: _chapters.isEmpty ? null : _toggleBookmark,
          ),
          IconButton(
            tooltip: l10n.ebookChapters,
            icon: const Icon(Icons.list_alt_outlined),
            onPressed: _chapters.isEmpty ? null : _openChapterList,
          ),
          IconButton(
            tooltip: l10n.ebookReaderSettings,
            icon: const Icon(Icons.text_fields_outlined),
            onPressed: _loading ? null : _openSettings,
          ),
        ],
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
          : Column(
              children: [
                if (chapter?.title != null && chapter!.title!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      chapter.title!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.foreground.withValues(alpha: 0.7),
                        fontSize: 13 * _prefs.fontScale,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                Expanded(
                  child: SelectionArea(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: HtmlWidget(
                        chapter?.htmlContent ?? '',
                        textStyle: TextStyle(
                          color: colors.foreground,
                          fontSize: 16 * _prefs.fontScale,
                          height: _prefs.lineHeight,
                        ),
                      ),
                    ),
                  ),
                ),
                _buildBottomBar(colors, l10n),
              ],
            ),
    );
  }

  Widget _buildBottomBar(
    ({Color background, Color foreground}) colors,
    AppLocalizations l10n,
  ) {
    final total = _chapters.length;
    return Container(
      color: colors.background,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<double>(
            valueListenable: _fractionNotifier,
            builder: (context, fraction, _) => LinearProgressIndicator(
              value: total == 0
                  ? 0
                  : ((_index + fraction) / total).clamp(0.0, 1.0),
              minHeight: 3,
              backgroundColor: colors.foreground.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(colors.foreground),
            ),
          ),
          Row(
            children: [
              IconButton(
                tooltip: l10n.ebookPreviousChapter,
                icon: const Icon(Icons.chevron_left),
                onPressed: _index > 0 ? () => _goToChapter(_index - 1) : null,
              ),
              Expanded(
                child: Text(
                  l10n.ebookChapterOf(_index + 1, total),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.foreground, fontSize: 13),
                ),
              ),
              IconButton(
                tooltip: l10n.ebookNextChapter,
                icon: const Icon(Icons.chevron_right),
                onPressed: _index < total - 1
                    ? () => _goToChapter(_index + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openChapterList() async {
    final index = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _chapters.length,
          itemBuilder: (context, i) {
            final title =
                _chapters[i].title ?? context.l10n.ebookChapterNumber(i + 1);
            final current = i == _index;
            return ListTile(
              dense: true,
              selected: current,
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: current
                    ? const TextStyle(fontWeight: FontWeight.bold)
                    : null,
              ),
              trailing: current ? const Icon(Icons.bookmark) : null,
              onTap: () => Navigator.pop(sheetContext, i),
            );
          },
        ),
      ),
    );
    if (index != null) await _goToChapter(index);
  }
}
