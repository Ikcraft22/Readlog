import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/cover_storage_service.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/use_cases/color_group.dart';
import '../../../domain/use_cases/color_ring.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/book_cover_widget.dart';
import 'settings_common.dart';

/// Colores de portada: extracción, generación por lote y anillo de colores.
class CoverColorsScreen extends StatefulWidget {
  const CoverColorsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<CoverColorsScreen> createState() => _CoverColorsScreenState();
}

class _CoverColorsScreenState extends State<CoverColorsScreen> {
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      final updated = await widget.repository.generateCoverColors();
      if (mounted) {
        showSettingsMessage(
          context,
          context.l10n.coverColorsGenerated(updated),
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repository = widget.repository;
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final pending = repository.booksPendingCoverColor.length;
        final books = repository.books;
        final stats = predominantTone(
          books,
          colorOf: (book) =>
              book.spineColorHex ??
              CoverStorageService.deterministicSpineColor(book.title),
        );
        return SettingsPage(
          title: l10n.settingsCoverColors,
          children: [
            Card(
              child: SwitchListTile.adaptive(
                key: const ValueKey('cover-colors-extract'),
                title: Text(l10n.coverColorsExtract),
                subtitle: Text(l10n.coverColorsExtractHint),
                value: settings.extractCoverColors,
                onChanged: (value) => repository.updateSettings(
                  settings.copyWith(extractCoverColors: value),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Web no guarda portadas en disco: no hay nada que generar.
            if (!kIsWeb) ...[
              if (pending == 0)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(l10n.coverColorsAllDone),
                  ),
                )
              else
                FilledButton.icon(
                  key: const ValueKey('cover-colors-generate'),
                  onPressed: _generating ? null : _generate,
                  icon: _generating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.color_lens_outlined),
                  label: Text(l10n.coverColorsGenerate(pending)),
                ),
              const SizedBox(height: 12),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      l10n.coverColorsRingTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    if (books.isEmpty)
                      Text(l10n.coverColorsEmpty)
                    else ...[
                      _ColorRing(books: books, settings: settings),
                      const SizedBox(height: 16),
                      Text(
                        l10n.coverColorsRingHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (stats != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  [
                    switch (stats.tone) {
                      ColorTone.warm => l10n.coverColorsToneWarm,
                      ColorTone.cold => l10n.coverColorsToneCold,
                      ColorTone.neutral => l10n.coverColorsToneNeutral,
                    },
                    if (stats.averagePages case final pages?)
                      l10n.coverColorsTonePages(pages),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Anillo que se explora tocando o deslizando: resalta la porción y muestra
/// en el centro el libro al que pertenece.
class _ColorRing extends StatefulWidget {
  const _ColorRing({required this.books, required this.settings});

  final List<Book> books;
  final AppSettings settings;

  @override
  State<_ColorRing> createState() => _ColorRingState();
}

class _ColorRingState extends State<_ColorRing> {
  static const _size = 260.0;

  static const _thumbExtent = 60.0;

  String? _selectedId;
  final _thumbs = ScrollController();

  @override
  void dispose() {
    _thumbs.dispose();
    super.dispose();
  }

  /// Deja la miniatura elegida en el centro de la fila.
  void _reveal(int index) {
    if (index < 0 || !_thumbs.hasClients) return;
    final position = _thumbs.position;
    final target =
        (index + 0.5) * _thumbExtent - position.viewportDimension / 2;
    _thumbs.animateTo(
      target.clamp(0.0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _select(Offset position, List<ColorRingSlice> slices) {
    final delta = position - const Offset(_size / 2, _size / 2);
    final slice = colorRingSliceAt(slices, math.atan2(delta.dy, delta.dx));
    if (slice != null && slice.bookId != _selectedId) {
      setState(() => _selectedId = slice.bookId);
      _reveal(slices.indexOf(slice));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final slices = colorRingSlices(
      widget.books,
      colorOf: (book) =>
          book.spineColorHex ??
          CoverStorageService.deterministicSpineColor(book.title),
    );
    final selected = widget.books
        .where((book) => book.id == _selectedId)
        .firstOrNull;
    final pages = selected?.pageCount ?? 0;

    final ring = GestureDetector(
      onTapDown: (details) => _select(details.localPosition, slices),
      onPanStart: (details) => _select(details.localPosition, slices),
      onPanUpdate: (details) => _select(details.localPosition, slices),
      child: SizedBox.square(
        dimension: _size,
        child: CustomPaint(
          key: const ValueKey('cover-colors-ring'),
          painter: _ColorRingPainter(slices, selected?.id),
          child: Center(
            child: SizedBox(
              width: 140,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selected?.title ??
                        l10n.coverColorsTotal(widget.books.length),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: selected == null
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium,
                  ),
                  if (pages > 0)
                    Text(
                      l10n.coverColorsPages(pages),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ring,
        if (selected != null)
          TextButton.icon(
            key: const ValueKey('cover-colors-open-book'),
            onPressed: () => context.push('/book/${selected.id}'),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: Text(l10n.coverColorsOpenBook),
          ),
        const SizedBox(height: 8),
        _thumbnails(slices),
      ],
    );
  }

  /// Miniaturas en el mismo orden que las porciones del anillo.
  Widget _thumbnails(List<ColorRingSlice> slices) {
    final byId = {for (final book in widget.books) book.id: book};
    // Siempre portada y sin insignias, sea cual sea la vista de la biblioteca.
    final settings = widget.settings.copyWith(
      viewMode: ShelfViewMode.cover,
      showFavoriteBadges: false,
      showGoalBadges: false,
      showRatingFinished: false,
    );
    return ScrollConfiguration(
      // En escritorio la fila también se arrastra con el ratón.
      behavior: ScrollConfiguration.of(context)
          .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      child: SingleChildScrollView(
        controller: _thumbs,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (index, slice) in slices.indexed)
              SizedBox(
                key: ValueKey('cover-colors-thumb-${slice.bookId}'),
                width: _thumbExtent,
                height: 84,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _selectedId == null || _selectedId == slice.bookId
                      ? 1
                      : 0.45,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: FittedBox(
                      child: BookShelfItemTile(
                        book: byId[slice.bookId]!,
                        shelfSlug: ShelfSlug.finished,
                        settings: settings,
                        isSelected: _selectedId == slice.bookId,
                        onTap: () {
                          setState(() => _selectedId = slice.bookId);
                          _reveal(index);
                        },
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColorRingPainter extends CustomPainter {
  const _ColorRingPainter(this.slices, this.selectedId);

  final List<ColorRingSlice> slices;
  final String? selectedId;

  static const _thickness = 38.0;

  /// Cuánto sobresale la porción elegida.
  static const _pop = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_thickness / 2 + _pop);
    for (final slice in slices) {
      final selected = slice.bookId == selectedId;
      final dimmed = selectedId != null && !selected;
      canvas.drawArc(
        selected ? rect.inflate(_pop / 2) : rect,
        slice.start,
        slice.sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? _thickness + _pop : _thickness
          ..color = Color(slice.color).withValues(alpha: dimmed ? 0.35 : 1),
      );
    }
    // Contorno fino solo en las porciones no seleccionadas: da forma a los oscuros.
    final center = size.center(Offset.zero);
    final outerRadius = size.width / 2 - _pop;
    final outerRect = Rect.fromCircle(center: center, radius: outerRadius);
    final innerRect = Rect.fromCircle(
      center: center,
      radius: outerRadius - _thickness,
    );
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.08);
    for (final slice in slices) {
      if (slice.bookId == selectedId) continue;
      final path = Path()
        ..arcTo(outerRect, slice.start, slice.sweep, true)
        ..arcTo(innerRect, slice.start + slice.sweep, -slice.sweep, false)
        ..close();
      canvas.drawPath(path, outline);
    }
  }

  // Solo el anillo capta el gesto: el resto de la tarjeta sigue desplazando.
  @override
  bool hitTest(Offset position) {
    final distance = (position - const Offset(130, 130)).distance;
    return distance <= 130 && distance >= 130 - _pop - _thickness;
  }

  @override
  bool shouldRepaint(_ColorRingPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.selectedId != selectedId;
}
