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
class ShelfLedgeBar extends StatelessWidget {
  const ShelfLedgeBar({
    super.key,
    required this.boardColorHex,
    required this.decorations,
    this.onTapDecoration,
    this.onAddDecoration,
    this.onDecorationChanged,
  });

  final int boardColorHex;
  final List<ShelfDecoration> decorations;
  final ValueChanged<ShelfDecoration>? onTapDecoration;

  /// Se llama al soltar una decoración tras arrastrarla o cambiarle el tamaño
  /// con el gesto de pellizco. Recibe la decoración con la nueva posición y
  /// escala.
  final ValueChanged<ShelfDecoration>? onDecorationChanged;
  final VoidCallback? onAddDecoration;

  @override
  Widget build(BuildContext context) {
    final base = Color(boardColorHex);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (decorations.isNotEmpty || onAddDecoration != null)
          SizedBox(
            height: 76,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final deco in decorations)
                      _PositionedDecoration(
                        decoration: deco,
                        maxWidth: constraints.maxWidth,
                        onTap: onTapDecoration == null
                            ? null
                            : () => onTapDecoration!(deco),
                        onChanged: onDecorationChanged,
                      ),
                    if (onAddDecoration != null)
                      Positioned(
                        right: 4,
                        bottom: 2,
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
        Container(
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ],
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
    required this.decoration,
    required this.maxWidth,
    this.onTap,
    this.onChanged,
  });

  final ShelfDecoration decoration;
  final double maxWidth;
  final VoidCallback? onTap;
  final ValueChanged<ShelfDecoration>? onChanged;

  @override
  State<_PositionedDecoration> createState() => _PositionedDecorationState();
}

class _PositionedDecorationState extends State<_PositionedDecoration> {
  static const double _minScale = 0.7;
  static const double _maxScale = 2.4;
  static const double _slotWidth = 44;

  double? _fraction;
  double? _scale;
  double _startFraction = 0;
  double _startScale = 1;
  double _startFocalX = 0;
  bool _changed = false;

  double get _maxFraction =>
      widget.maxWidth <= _slotWidth ? 0.0 : (widget.maxWidth - _slotWidth) / widget.maxWidth;

  @override
  void didUpdateWidget(_PositionedDecoration oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.decoration;
    final now = widget.decoration;
    if (old.positionFraction != now.positionFraction ||
        old.scale != now.scale ||
        old.id != now.id) {
      _fraction = null;
      _scale = null;
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startFraction = _fraction ?? widget.decoration.positionFraction;
    _startScale = _scale ?? widget.decoration.scale;
    _startFocalX = details.focalPoint.dx;
    _changed = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (widget.maxWidth <= 0) return;
    setState(() {
      _changed = true;
      _fraction = (_startFraction +
              (details.focalPoint.dx - _startFocalX) / widget.maxWidth)
          .clamp(0.0, _maxFraction)
          .toDouble();
      _scale = (_startScale * details.scale)
          .clamp(_minScale, _maxScale)
          .toDouble();
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final onChanged = widget.onChanged;
    if (onChanged == null || !_changed) return;
    onChanged(
      widget.decoration.copyWith(
        positionFraction: _fraction ?? widget.decoration.positionFraction,
        scale: _scale ?? widget.decoration.scale,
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

    final scale = _scale ?? widget.decoration.scale;
    final fraction = _fraction ?? widget.decoration.positionFraction;
    final size = (30 * scale).clamp(20.0, 68.0).toDouble();
    final left = math.max(
      4.0,
      math.min(widget.maxWidth - _slotWidth, fraction * widget.maxWidth),
    );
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
            padding: const EdgeInsets.all(6),
            child: DecorationGlyph(item: found, size: size),
          ),
        ),
      ),
    );
  }
}
