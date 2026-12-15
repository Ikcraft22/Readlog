import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/services/cover_storage_service.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../../l10n/context_localizations.dart';

class BookShelfItemTile extends StatelessWidget {
  const BookShelfItemTile({
    super.key,
    required this.book,
    required this.shelfSlug,
    required this.settings,
    this.isSelected = false,
    this.selectionMode = false,
    this.isInGoal = false,
    this.forceSpine = false,
    required this.onTap,
    this.onLongPress,
  });

  final Book book;
  final ShelfSlug shelfSlug;
  final AppSettings settings;
  final bool isSelected;
  final bool selectionMode;
  final bool isInGoal;
  final bool forceSpine;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  bool get _showSpine {
    if (forceSpine || settings.viewMode == ShelfViewMode.spine3d) return true;
    if (settings.viewMode == ShelfViewMode.mixed) {
      return book.hashCode.isEven || book.localSpinePath != null;
    }
    return false;
  }

  bool get _showProgress {
    return switch (shelfSlug) {
      ShelfSlug.reading => settings.showProgressReading,
      ShelfSlug.toRead => settings.showProgressToRead,
      ShelfSlug.abandoned => settings.showProgressAbandoned,
      _ => false,
    };
  }

  bool get _showRating =>
      shelfSlug == ShelfSlug.finished &&
      settings.showRatingFinished &&
      (book.rating ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final height = settings.bookHeight.height;
    final width = _showSpine
        ? (height * 0.25).clamp(32.0, 52.0)
        : height * 0.67;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_showSpine ? 5 : 8),
          border: isSelected
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2.5,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.42),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(_showSpine ? 4 : 7),
              child: _showSpine
                  ? _SpineView(book: book, width: width, height: height)
                  : _CoverView(book: book, width: width, height: height),
            ),
            if (settings.showFavoriteBadges && book.isFavorite)
              const Positioned(
                top: 4,
                right: 4,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black87,
                  child: Icon(
                    Icons.favorite,
                    size: 12,
                    color: Color(0xFFF28482),
                  ),
                ),
              ),
            if (settings.showGoalBadges && isInGoal)
              Positioned(
                top: 4,
                left: 4,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black87,
                  child: Icon(
                    Icons.flag_rounded,
                    size: 12,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            if (_showProgress && book.progressPercent > 0)
              Positioned(
                left: 4,
                right: 4,
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(
                        value: book.progressFraction,
                        minHeight: 3,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${book.progressPercent}%',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_showRating)
              Positioned(
                left: 4,
                right: 4,
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 11,
                        color: Color(0xFFFFB703),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        book.rating!.toStringAsFixed(
                          book.rating! % 1 == 0 ? 0 : 1,
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (selectionMode)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.black87,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    isSelected ? Icons.check : Icons.circle_outlined,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class BookCoverThumbnail extends StatelessWidget {
  const BookCoverThumbnail({
    super.key,
    required this.book,
    this.width = 56,
    this.height = 84,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: _CoverView(book: book, width: width, height: height),
    );
  }
}

class _CoverView extends StatelessWidget {
  const _CoverView({
    required this.book,
    required this.width,
    required this.height,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb &&
        book.localCoverPath != null &&
        book.localCoverPath!.isNotEmpty) {
      final f = File(book.localCoverPath!);
      if (f.existsSync()) {
        return Image.file(f, width: width, height: height, fit: BoxFit.cover);
      }
    }
    if (book.coverUrl != null && book.coverUrl!.isNotEmpty) {
      return Image.network(
        book.coverUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            _FallbackCover(book: book, width: width, height: height),
      );
    }
    return _FallbackCover(book: book, width: width, height: height);
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({
    required this.book,
    required this.width,
    required this.height,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final baseColor = Color(
      book.spineColorHex ??
          CoverStorageService.deterministicSpineColor(book.title),
    );
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [baseColor, Color.lerp(baseColor, Colors.black, 0.45)!],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 48;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                book.title,
                maxLines: compact ? 2 : 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: width < 65 ? 9 : 11.5,
                  height: 1.15,
                ),
              ),
              if (!compact)
                Text(
                  book.primaryAuthor,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: width < 65 ? 8 : 9.5,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SpineView extends StatelessWidget {
  const _SpineView({
    required this.book,
    required this.width,
    required this.height,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb &&
        book.localSpinePath != null &&
        book.localSpinePath!.isNotEmpty) {
      final f = File(book.localSpinePath!);
      if (f.existsSync()) {
        return Image.file(f, width: width, height: height, fit: BoxFit.cover);
      }
    }

    final spineColor = Color(
      book.spineColorHex ??
          CoverStorageService.deterministicSpineColor(book.title),
    );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color.lerp(spineColor, Colors.black, 0.28)!,
            spineColor,
            Color.lerp(spineColor, Colors.white, 0.14)!,
            Color.lerp(spineColor, Colors.black, 0.32)!,
          ],
          stops: const [0.0, 0.2, 0.75, 1.0],
        ),
      ),
      child: Center(
        child: RotatedBox(
          quarterTurns: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Repisa visual inferior del estante con soporte para decoraciones (Rincones de Libro).
class ShelfLedgeBar extends StatefulWidget {
  const ShelfLedgeBar({
    super.key,
    required this.boardColorHex,
    required this.decorations,
    this.onTapDecoration,
    this.onAddDecoration,
    this.onDecorationChanged,
    this.child,
    this.rowHeight = 112,
    this.reservedLeft = 0,
  });

  /// Fila de libros que se apoya sobre la tabla (opcional).
  final Widget? child;

  /// Altura de la fila de libros/decoraciones sobre la tabla.
  final double rowHeight;

  /// Ancho que ocupan los libros a la izquierda; las decoraciones no se
  /// colocan encima de ese espacio.
  final double reservedLeft;

  final int boardColorHex;
  final List<ShelfDecoration> decorations;
  final ValueChanged<ShelfDecoration>? onTapDecoration;

  /// Se llama al soltar una decoración tras arrastrarla o cambiarle el tamaño
  /// con el gesto de pellizco. Recibe la decoración con la nueva posición y
  /// escala.
  final ValueChanged<ShelfDecoration>? onDecorationChanged;
  final VoidCallback? onAddDecoration;

  @override
  State<ShelfLedgeBar> createState() => _ShelfLedgeBarState();
}

class _ShelfLedgeBarState extends State<ShelfLedgeBar> {
  /// Hueco donde caerá la decoración que se está arrastrando: (izquierda, ancho).
  ({double left, double width})? _ghost;

  @override
  Widget build(BuildContext context) {
    final base = Color(widget.boardColorHex);
    final decorations = widget.decorations;
    final onAddDecoration = widget.onAddDecoration;
    final hasStrip =
        widget.child != null ||
        decorations.isNotEmpty ||
        onAddDecoration != null;
    const plankHeight = 28.0;
    final stripHeight = widget.rowHeight;
    // Las decoraciones se apoyan sobre la cara superior de la tabla.
    const overlap = 9.0;
    final plank = Image.asset(
      'assets/shelf/plank.png',
      height: plankHeight,
      width: double.infinity,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      color: Color.lerp(Colors.white, base, 0.45),
      colorBlendMode: BlendMode.modulate,
      errorBuilder: (context, error, stackTrace) => _FlatPlank(base: base),
    );
    final plankShadow = DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox(height: plankHeight - 8, width: double.infinity),
    );
    if (!hasStrip) {
      return Stack(
        children: [
          Positioned(left: 0, right: 0, bottom: 0, child: plankShadow),
          plank,
        ],
      );
    }
    return SizedBox(
      height: stripHeight + plankHeight - overlap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, right: 0, bottom: 0, child: plankShadow),
          Positioned(left: 0, right: 0, bottom: 0, child: plank),
          if (widget.child != null)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: stripHeight,
              child: widget.child!,
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: stripHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;
                final maxHeight = constraints.maxHeight;
                final ghost = _ghost;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (ghost != null)
                      Positioned(
                        left: ghost.left,
                        width: ghost.width,
                        bottom: 0,
                        height: ghost.width,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    for (final deco in decorations)
                      _PositionedDecoration(
                        key: ValueKey(deco.id),
                        decoration: deco,
                        maxWidth: maxWidth,
                        maxHeight: maxHeight,
                        reservedLeft: widget.reservedLeft,
                        siblings: [
                          for (final other in decorations)
                            if (other.id != deco.id)
                              _slotOf(other, maxWidth, maxHeight),
                        ],
                        onGhost: (value) {
                          if (_ghost == value) return;
                          setState(() => _ghost = value);
                        },
                        onTap: widget.onTapDecoration == null
                            ? null
                            : () => widget.onTapDecoration!(deco),
                        onChanged: widget.onDecorationChanged,
                      ),
                    if (onAddDecoration != null)
                      Positioned(
                        right: 4,
                        bottom: overlap + 2,
                        child: IconButton.filledTonal(
                          onPressed: onAddDecoration,
                          icon: const Icon(Icons.add_rounded, size: 16),
                          tooltip: context.l10n.shelfDecorationTooltip,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 28,
                            height: 28,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

const double _decoPadding = 3;
const double _decoGap = 3;

double _decoSize(double scale, double maxHeight) => (46 * scale)
    .clamp(30.0, math.max(30.0, math.min(104.0, maxHeight - 14)))
    .toDouble();

/// Posición (izquierda, ancho) que ocupa una decoración guardada.
({double left, double width}) _slotOf(
  ShelfDecoration deco,
  double maxWidth,
  double maxHeight,
) {
  final width = _decoSize(deco.scale, maxHeight) + _decoPadding * 2;
  final left = math.max(
    4.0,
    math.min(maxWidth - width, deco.positionFraction * maxWidth),
  );
  return (left: left, width: width);
}

/// Busca el hueco libre más cercano a [desired] para un objeto de [width],
/// evitando los libros (a la izquierda) y las demás decoraciones, con un
/// margen de [_decoGap]. Devuelve null si no cabe.
double? _resolveSlot({
  required double desired,
  required double width,
  required double maxWidth,
  required double reservedLeft,
  required List<({double left, double width})> siblings,
}) {
  var minLeft = 4.0;
  // Si los libros llenan casi toda la fila no hay forma de evitarlos.
  if (reservedLeft > 0 && reservedLeft < maxWidth - width - _decoGap) {
    minLeft = reservedLeft + _decoGap;
  }
  final maxLeft = maxWidth - width;
  if (maxLeft < minLeft) return null;
  final blocked = [
    for (final s in siblings) (s.left - _decoGap, s.left + s.width + _decoGap),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  double? best;
  var cursor = minLeft;
  void consider(double from, double to) {
    // Rango válido de "left": [from, to - width].
    final hi = to - width;
    if (hi < from) return;
    final candidate = desired.clamp(from, hi).toDouble();
    if (best == null || (candidate - desired).abs() < (best! - desired).abs()) {
      best = candidate;
    }
  }

  for (final block in blocked) {
    if (block.$1 > cursor) consider(cursor, math.min(block.$1, maxWidth));
    cursor = math.max(cursor, block.$2);
  }
  if (cursor < maxWidth) consider(cursor, maxWidth);
  return best;
}

/// Tabla plana de respaldo si falta la imagen de madera.
class _FlatPlank extends StatelessWidget {
  const _FlatPlank({required this.base});

  final Color base;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, Colors.white, 0.16)!,
            base,
            Color.lerp(base, Colors.black, 0.45)!,
          ],
        ),
      ),
    );
  }
}

/// Ilustración de una decoración de estante, con el icono como respaldo.
class DecorationGlyph extends StatelessWidget {
  const DecorationGlyph({super.key, required this.item, required this.size});

  final DecorationCatalogItem? item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final current = item;
    if (current == null) {
      return Icon(
        Icons.auto_awesome_rounded,
        size: size,
        color: const Color(0xFFFFB703),
      );
    }
    return Image.asset(
      current.assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) =>
          Icon(current.icon, size: size, color: Color(current.colorHex)),
    );
  }
}

class _PositionedDecoration extends StatefulWidget {
  const _PositionedDecoration({
    super.key,
    required this.decoration,
    required this.maxWidth,
    required this.maxHeight,
    required this.reservedLeft,
    required this.siblings,
    required this.onGhost,
    this.onTap,
    this.onChanged,
  });

  final ShelfDecoration decoration;
  final double maxWidth;
  final double maxHeight;
  final double reservedLeft;
  final List<({double left, double width})> siblings;
  final ValueChanged<({double left, double width})?> onGhost;
  final VoidCallback? onTap;
  final ValueChanged<ShelfDecoration>? onChanged;

  @override
  State<_PositionedDecoration> createState() => _PositionedDecorationState();
}

class _PositionedDecorationState extends State<_PositionedDecoration> {
  static const double _minScale = 0.7;
  static const double _maxScale = 2.4;

  double? _left;
  double? _scale;
  double _startLeft = 0;
  double _startScale = 1;
  double _startFocalX = 0;
  bool _changed = false;

  double get _currentScale => _scale ?? widget.decoration.scale;

  double get _currentWidth =>
      _decoSize(_currentScale, widget.maxHeight) + _decoPadding * 2;

  double get _savedLeft => _slotOf(
    widget.decoration,
    widget.maxWidth,
    widget.maxHeight,
  ).left;

  @override
  void didUpdateWidget(_PositionedDecoration oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.decoration;
    final now = widget.decoration;
    if (old.positionFraction != now.positionFraction ||
        old.scale != now.scale ||
        old.id != now.id) {
      _left = null;
      _scale = null;
    }
  }

  double? _snap() => _resolveSlot(
    desired: _left ?? _savedLeft,
    width: _currentWidth,
    maxWidth: widget.maxWidth,
    reservedLeft: widget.reservedLeft,
    siblings: widget.siblings,
  );

  void _onScaleStart(ScaleStartDetails details) {
    _startLeft = _left ?? _savedLeft;
    _startScale = _currentScale;
    _startFocalX = details.focalPoint.dx;
    _changed = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (widget.maxWidth <= 0) return;
    setState(() {
      _changed = true;
      _scale = (_startScale * details.scale)
          .clamp(_minScale, _maxScale)
          .toDouble();
      _left = (_startLeft + details.focalPoint.dx - _startFocalX)
          .clamp(0.0, math.max(0.0, widget.maxWidth - _currentWidth))
          .toDouble();
    });
    final snapped = _snap();
    widget.onGhost(snapped == null ? null : (left: snapped, width: _currentWidth));
  }

  void _onScaleEnd(ScaleEndDetails details) {
    widget.onGhost(null);
    final onChanged = widget.onChanged;
    if (onChanged == null || !_changed) return;
    final snapped = _snap();
    if (snapped == null) {
      // No cabe: vuelve a su sitio y tamaño anteriores.
      setState(() {
        _left = null;
        _scale = null;
      });
      return;
    }
    setState(() => _left = snapped);
    onChanged(
      widget.decoration.copyWith(
        positionFraction: snapped / widget.maxWidth,
        scale: _currentScale,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    DecorationCatalogItem? found;
    for (final list in ReadlogCatalogs.decorationCategories.values) {
      for (final item in list) {
        if (item.key == widget.decoration.itemKey) {
          found = item;
          break;
        }
      }
      if (found != null) break;
    }

    final size = _decoSize(_currentScale, widget.maxHeight);
    final left = _left ?? _savedLeft;
    final editable = widget.onChanged != null;

    return Positioned(
      left: left,
      bottom: 0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onScaleStart: editable ? _onScaleStart : null,
        onScaleUpdate: editable ? _onScaleUpdate : null,
        onScaleEnd: editable ? _onScaleEnd : null,
        child: Tooltip(
          message: l10n.decorationEditTooltip(found?.label ?? l10n.decoration),
          child: Padding(
            padding: const EdgeInsets.all(_decoPadding),
            child: DecorationGlyph(item: found, size: size),
          ),
        ),
      ),
    );
  }
}
