import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/services/cover_storage_service.dart';
import '../../../domain/use_cases/spine_text_color.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';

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
    if (forceSpine ||
        settings.viewMode == ShelfViewMode.spine3d ||
        settings.viewMode == ShelfViewMode.spineFlat) {
      return true;
    }
    if (settings.viewMode == ShelfViewMode.mixed) {
      return _hasSpinePhoto || book.hashCode % 3 != 0;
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

  /// Ancho que ocupa el libro en el estante (el estante lo usa para repartir
  /// los objetos en filas).
  bool get _hasSpinePhoto =>
      book.localSpinePath != null && book.localSpinePath!.isNotEmpty;

  /// Lomo rectangular (foto del lomo, o color de portada y titulo): se usa con
  /// foto propia, cuando el modo elegido es «Lomo plano» y en modo mixto en los
  /// libros sin foto de lomo que no se muestran como lomo 3D.
  bool get _flatSpine {
    if (!_showSpine) return false;
    if (_hasSpinePhoto || settings.viewMode == ShelfViewMode.spineFlat) {
      return true;
    }
    if (settings.viewMode == ShelfViewMode.mixed) {
      return book.hashCode % 3 == 2;
    }
    return false;
  }

  double get width {
    final height = settings.bookHeight.height;
    // Con foto de lomo se usa el ancho estrecho de siempre; sin ella el libro
    // se muestra de pie, con su portada, y ocupa el ancho de una portada.
    if (_flatSpine) {
      return (height * 0.25).clamp(32.0, 52.0).toDouble();
    }
    if (_showSpine) {
      // Cubo 2.5D: el ancho se calcula para que la cara de la portada
      // conserve su proporcion (~0,67) y no se recorte; el lomo se suma.
      const coverAspect = 0.67;
      const rise =
          _kCornerFraction * _kSpineTilt + (1 - _kCornerFraction) * _kCoverTilt;
      return coverAspect *
          height /
          ((1 - _kCornerFraction) + coverAspect * rise);
    }
    return height * 0.67;
  }

  @override
  Widget build(BuildContext context) {
    final height = settings.bookHeight.height;
    final width = this.width;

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
          boxShadow: (_showSpine && !_flatSpine)
              ? null
              : [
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
                  ? (_flatSpine
                        ? _SpineView(book: book, width: width, height: height)
                        : _StandingBookView(
                            book: book,
                            width: width,
                            height: height,
                          ))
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
                left: _showSpine ? 2 : 4,
                right: _showSpine ? 2 : 4,
                bottom: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: _showSpine ? 2 : 5,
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
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${book.progressPercent}%',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_showRating)
              Positioned(
                left: _showSpine ? 2 : 4,
                right: _showSpine ? 2 : 4,
                bottom: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: _showSpine ? 2 : 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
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

/// Lomo pequeño de un libro (imagen propia o color con el título), para
/// tarjetas compactas como la miniestantería del Perfil.
class BookSpineThumbnail extends StatelessWidget {
  const BookSpineThumbnail({
    super.key,
    required this.book,
    this.width = 22,
    this.height = 64,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: _SpineView(book: book, width: width, height: height),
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
    final textColor = spineTextColor(baseColor);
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
                  color: textColor,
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
                    color: textColor.withValues(alpha: 0.78),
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

/// Libro de pie visto de frente: una franja de lomo a la izquierda y la
/// portada a la derecha, con un poco de sombra de bisel.
// Libro de pie como cubo 2.5D visto desde una esquina: lomo a la izquierda,
// portada a la derecha y tapa de paginas arriba. Ajusta estas constantes para
// cambiar el aspecto sin tocar la geometria.
const double _kCornerFraction = 0.30; // ancho del lomo / ancho del libro
const double _kSpineTilt = 0.12; // tan de la inclinacion del lomo
const double _kCoverTilt = 0.16; // tan de la inclinacion de la portada

class _StandingBookView extends StatelessWidget {
  const _StandingBookView({
    required this.book,
    required this.width,
    required this.height,
  });

  final Book book;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final spineColor = Color(
      book.spineColorHex ??
          CoverStorageService.deterministicSpineColor(book.title),
    );
    final hasFrontImage =
        (book.localCoverPath?.isNotEmpty ?? false) ||
        (book.coverUrl?.isNotEmpty ?? false);

    final cornerX = width * _kCornerFraction;
    final coverW = width - cornerX;
    final riseLeft = cornerX * _kSpineTilt;
    final riseRight = coverW * _kCoverTilt;
    final cornerTop = riseLeft + riseRight;
    final faceH = height - cornerTop;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CubeTopPainter(
                cornerX: cornerX,
                cornerTop: cornerTop,
                riseLeft: riseLeft,
                riseRight: riseRight,
              ),
            ),
          ),
          // Cara izquierda: lomo, se aleja hacia la izquierda.
          Positioned(
            left: 0,
            top: cornerTop,
            width: cornerX,
            height: faceH,
            child: Transform(
              alignment: Alignment.topRight,
              transform: Matrix4.skewY(math.atan(_kSpineTilt)),
              child: _StandingSpineStrip(
                book: book,
                color: spineColor,
                width: cornerX,
                height: faceH,
                // Sin portada, la de reserva ya muestra el titulo.
                showTitle: hasFrontImage,
              ),
            ),
          ),
          // Cara derecha: portada, se aleja hacia la derecha.
          Positioned(
            left: cornerX,
            top: cornerTop,
            width: coverW,
            height: faceH,
            child: Transform(
              alignment: Alignment.topLeft,
              transform: Matrix4.skewY(-math.atan(_kCoverTilt)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _CoverView(book: book, width: coverW, height: faceH),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x33FFFFFF),
                          Color(0x00000000),
                          Color(0x40000000),
                        ],
                        stops: [0.0, 0.25, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Arista de la esquina cercana.
          Positioned(
            left: cornerX - 0.5,
            top: cornerTop,
            width: 1,
            height: faceH,
            child: const ColoredBox(color: Color(0x66FFFFFF)),
          ),
        ],
      ),
    );
  }
}

class _CubeTopPainter extends CustomPainter {
  const _CubeTopPainter({
    required this.cornerX,
    required this.cornerTop,
    required this.riseLeft,
    required this.riseRight,
  });

  final double cornerX;
  final double cornerTop;
  final double riseLeft;
  final double riseRight;

  @override
  void paint(Canvas canvas, Size size) {
    // Sombra suave de apoyo bajo la esquina cercana.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 1),
        width: size.width * 0.95,
        height: 7,
      ),
      Paint()
        ..color = const Color(0x99000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    final corner = Offset(cornerX, cornerTop);
    final left = Offset(0, cornerTop - riseLeft);
    final right = Offset(size.width, cornerTop - riseRight);
    final back = Offset(size.width - cornerX, cornerTop - riseLeft - riseRight);
    final top = Path()
      ..moveTo(corner.dx, corner.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(back.dx, back.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(
      top,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFF6EEDF), Color(0xFFD8CBB2)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0x55000000),
    );
  }

  @override
  bool shouldRepaint(_CubeTopPainter old) =>
      old.cornerX != cornerX ||
      old.cornerTop != cornerTop ||
      old.riseLeft != riseLeft ||
      old.riseRight != riseRight;
}

class _StandingSpineStrip extends StatelessWidget {
  const _StandingSpineStrip({
    required this.book,
    required this.color,
    required this.width,
    required this.height,
    required this.showTitle,
  });

  final Book book;
  final Color color;
  final double width;
  final double height;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color.lerp(color, Colors.black, 0.35)!,
            color,
            Color.lerp(color, Colors.white, 0.12)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: !showTitle
          ? null
          : Center(
              child: RotatedBox(
                quarterTurns: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: spineTextColor(color),
                      fontSize: width < 16 ? 8.5 : 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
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
              style: TextStyle(
                color: spineTextColor(spineColor),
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

/// Tabla de madera de un estante, con una franja de objetos apoyada encima.
///
/// [child] llena la franja de [rowHeight] de alto y [overlay] cubre la tabla
/// entera (franja y madera), por ejemplo para los botones "+" del modo edición.
/// Sin [child] solo se dibuja la tabla.
class ShelfLedgeBar extends StatelessWidget {
  const ShelfLedgeBar({
    super.key,
    required this.boardColorHex,
    this.rowHeight = 112,
    this.lightingStyle = 'none',
    this.child,
    this.overlay,
  });

  final int boardColorHex;

  /// Altura de la franja de objetos sobre la tabla.
  final double rowHeight;

  /// Iluminación sobre el estante: 'none', 'warm', 'cool', 'spotlight'.
  final String lightingStyle;

  /// Objetos que se apoyan sobre la tabla (opcional).
  final Widget? child;

  /// Capa que cubre la franja y la madera (opcional).
  final Widget? overlay;

  /// Alto de la madera.
  static const double plankHeight = 28.0;

  /// Cuánto se hunden los objetos en la cara superior de la tabla.
  static const double overlap = 9.0;

  /// Alto total de una tabla con una franja de [stripHeight].
  static double totalHeight(double stripHeight) =>
      stripHeight + plankHeight - overlap;

  @override
  Widget build(BuildContext context) {
    final base = Color(boardColorHex);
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
    final strip = child;
    if (strip == null) {
      return Stack(
        children: [
          Positioned(left: 0, right: 0, bottom: 0, child: plankShadow),
          plank,
        ],
      );
    }
    return SizedBox(
      height: totalHeight(rowHeight),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, right: 0, bottom: 0, child: plankShadow),
          Positioned(left: 0, right: 0, bottom: 0, child: plank),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: rowHeight,
            child: strip,
          ),
          if (lightingStyle != 'none')
            Positioned.fill(
              child: IgnorePointer(
                child: _ShelfLightingGlow(style: lightingStyle),
              ),
            ),
          if (overlay != null) Positioned.fill(child: overlay!),
        ],
      ),
    );
  }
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
  const DecorationGlyph({
    super.key,
    required this.item,
    required this.size,
    this.height,
  });

  final DecorationCatalogItem? item;
  final double size;

  /// Alto del dibujo; si es null, es cuadrado ([size] x [size]).
  final double? height;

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
      height: height ?? size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) =>
          Icon(current.icon, size: size, color: Color(current.colorHex)),
    );
  }
}

class _ShelfLightingGlow extends StatelessWidget {
  const _ShelfLightingGlow({required this.style});

  final String style;

  @override
  Widget build(BuildContext context) {
    final (
      Color glowColor,
      double peakAlpha,
      Alignment center,
    ) = switch (style) {
      'warm' => (const Color(0xFFFFD584), 0.22, Alignment.topCenter),
      'cool' => (const Color(0xFFA8D5FF), 0.20, Alignment.topCenter),
      'spotlight' => (const Color(0xFFFFE7AD), 0.30, const Alignment(0, -1.1)),
      _ => (Colors.transparent, 0.0, Alignment.topCenter),
    };
    if (peakAlpha <= 0) return const SizedBox.shrink();

    if (style == 'spotlight') {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: center,
            radius: 1.05,
            colors: [
              glowColor.withValues(alpha: peakAlpha),
              glowColor.withValues(alpha: peakAlpha * 0.35),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            glowColor.withValues(alpha: peakAlpha),
            glowColor.withValues(alpha: peakAlpha * 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

/// Fondo de pared detrás de la estantería (adaptado a tema claro u oscuro).
class ShelfWallBackdrop extends StatelessWidget {
  const ShelfWallBackdrop({
    super.key,
    required this.wallStyle,
    required this.child,
  });

  final String wallStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (wallStyle == 'none') return child;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _ShelfWallPainter(wallStyle: wallStyle, isDark: isDark),
      child: child,
    );
  }
}

class _ShelfWallPainter extends CustomPainter {
  const _ShelfWallPainter({required this.wallStyle, required this.isDark});

  final String wallStyle;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    switch (wallStyle) {
      case 'plaster':
        final base = isDark ? const Color(0xFF1A1816) : const Color(0xFFF3ECE1);
        canvas.drawRect(Offset.zero & size, Paint()..color = base);
        final dotPaint = Paint()
          ..color = (isDark ? Colors.white : Colors.brown).withValues(
            alpha: 0.035,
          );
        for (var y = 10.0; y < size.height; y += 26) {
          for (var x = 10.0; x < size.width; x += 26) {
            canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
          }
        }
      case 'wood_panel':
        final base = isDark ? const Color(0xFF1B1410) : const Color(0xFFEBE0D0);
        canvas.drawRect(Offset.zero & size, Paint()..color = base);
        final linePaint = Paint()
          ..color = (isDark ? Colors.black : Colors.brown).withValues(
            alpha: isDark ? 0.35 : 0.14,
          )
          ..strokeWidth = 1.5;
        for (var x = 0.0; x < size.width; x += 56) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
        }
      case 'brick':
        final base = isDark ? const Color(0xFF1D1514) : const Color(0xFFF1E5DF);
        canvas.drawRect(Offset.zero & size, Paint()..color = base);
        final mortar = Paint()
          ..color = (isDark ? Colors.white : Colors.brown).withValues(
            alpha: 0.07,
          )
          ..strokeWidth = 1.2;
        const rowH = 30.0;
        const brickW = 64.0;
        var rowIndex = 0;
        for (var y = 0.0; y < size.height; y += rowH) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), mortar);
          final offset = rowIndex.isEven ? 0.0 : brickW / 2;
          for (var x = offset; x < size.width; x += brickW) {
            canvas.drawLine(Offset(x, y), Offset(x, y + rowH), mortar);
          }
          rowIndex++;
        }
      case 'library_dark':
        final base = isDark ? const Color(0xFF111916) : const Color(0xFFE2EAE4);
        canvas.drawRect(Offset.zero & size, Paint()..color = base);
        final frame = Paint()
          ..color = (isDark ? const Color(0xFF284237) : const Color(0xFF9FB5A6))
              .withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        for (var x = 16.0; x < size.width - 16; x += 120) {
          canvas.drawRect(Rect.fromLTWH(x, 12, 96, size.height - 24), frame);
        }
    }
  }

  @override
  bool shouldRepaint(_ShelfWallPainter oldDelegate) =>
      wallStyle != oldDelegate.wallStyle || isDark != oldDelegate.isDark;
}
