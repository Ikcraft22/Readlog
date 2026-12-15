import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../domain/models/shelf.dart';
import '../../../l10n/context_localizations.dart';
import 'book_cover_widget.dart';
import 'shelf_layout.dart';

/// Un libro ya construido, con el ancho que ocupa en el estante.
class ShelfBookEntry {
  const ShelfBookEntry({
    required this.id,
    required this.width,
    required this.child,
  });

  final String id;
  final double width;
  final Widget child;
}

/// Libros y decoraciones de un estante repartidos en una o varias tablas.
///
/// Cuando un objeto no cabe antes del final de la tabla, pasa a una tabla
/// nueva. Solo se dibujan tablas con objetos: nunca queda una vacía. En modo
/// edición aparece un "+" en cada hueco (uno solo entre dos objetos
/// contiguos), las decoraciones muestran una ✕ y se pueden arrastrar a otro
/// hueco.
class ShelfRows extends StatelessWidget {
  const ShelfRows({
    super.key,
    required this.boardColorHex,
    required this.rowHeight,
    required this.bookGap,
    required this.books,
    required this.decorations,
    this.lightingStyle = 'none',
    this.editMode = false,
    this.onTapDecoration,
    this.onRemoveDecoration,
    this.onAddDecorationAt,
    this.onMoveDecoration,
  });

  final int boardColorHex;
  final double rowHeight;

  /// Separación entre dos libros contiguos.
  final double bookGap;
  final List<ShelfBookEntry> books;
  final List<ShelfDecoration> decorations;
  final String lightingStyle;
  final bool editMode;
  final ValueChanged<ShelfDecoration>? onTapDecoration;
  final ValueChanged<ShelfDecoration>? onRemoveDecoration;

  /// Se toca un "+": recibe el valor de `positionFraction` para la nueva
  /// decoración.
  final ValueChanged<double>? onAddDecorationAt;

  /// Se suelta una decoración sobre un "+": recibe la decoración y su nuevo
  /// `positionFraction`.
  final void Function(ShelfDecoration deco, double position)? onMoveDecoration;

  static const double _hitPadding = 3;
  static const double _markerSize = 22;

  @override
  Widget build(BuildContext context) {
    // Sin libros no hay tabla: así un estante vacío no deja restos en la UI.
    if (books.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final entries = orderShelfEntries(
          books: [for (final b in books) (id: b.id, width: b.width)],
          decorations: decorations,
          decorationWidth: (d) =>
              shelfDecorationBox(d.itemKey, d.scale, rowHeight).width,
        );
        final rows = layoutShelfRows(
          entries: entries,
          maxWidth: maxWidth,
          bookGap: bookGap,
        );
        final markers = editMode
            ? shelfGapMarkers(
                rows,
                maxWidth: maxWidth,
                entryCount: entries.length,
                halfSize: _markerSize / 2,
              )
            : const <ShelfGapMarker>[];
        final bookById = {for (final b in books) b.id: b};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: 14),
              _buildRow(
                context,
                entries: entries,
                row: rows[r],
                markers: [
                  for (final m in markers)
                    if (m.row == r) m,
                ],
                bookById: bookById,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required List<ShelfEntry> entries,
    required List<ShelfPlacement> row,
    required List<ShelfGapMarker> markers,
    required Map<String, ShelfBookEntry> bookById,
  }) {
    var hasBook = false;
    var tallest = 0.0;
    for (final p in row) {
      final deco = p.entry.decoration;
      if (deco == null) {
        hasBook = true;
      } else {
        tallest = math.max(
          tallest,
          shelfDecorationBox(deco.itemKey, deco.scale, rowHeight).height,
        );
      }
    }
    // Una tabla solo con decoraciones es más baja que una con libros.
    final stripHeight = hasBook
        ? rowHeight
        : math.min(rowHeight, math.max(52.0, tallest + 22));

    final items = <Widget>[];
    for (final p in row) {
      final deco = p.entry.decoration;
      if (deco == null) {
        final book = bookById[p.entry.id];
        if (book == null) continue;
        items.add(
          Positioned(
            key: ValueKey('book-${book.id}'),
            left: p.left,
            bottom: 0,
            child: book.child,
          ),
        );
      } else {
        items.add(
          Positioned(
            key: ValueKey('deco-${deco.id}'),
            left: p.left - _hitPadding,
            bottom: 0,
            child: _DecorationItem(
              decoration: deco,
              box: shelfDecorationBox(deco.itemKey, deco.scale, rowHeight),
              hitPadding: _hitPadding,
              editMode: editMode,
              onTap: onTapDecoration == null
                  ? null
                  : () => onTapDecoration!(deco),
              onRemove: onRemoveDecoration == null
                  ? null
                  : () => onRemoveDecoration!(deco),
            ),
          ),
        );
      }
    }

    Widget? overlay;
    if (markers.isNotEmpty) {
      overlay = Stack(
        clipBehavior: Clip.none,
        children: [
          for (final m in markers)
            Positioned(
              key: ValueKey('gap-${m.gapIndex}'),
              left: m.center - _markerSize / 2,
              // Centrado en la cara frontal de la madera.
              top: stripHeight - 3,
              child: DragTarget<ShelfDecoration>(
                onWillAcceptWithDetails: (details) =>
                    _canMove(entries, details.data, m.gapIndex),
                onAcceptWithDetails: (details) =>
                    _move(entries, details.data, m.gapIndex),
                builder: (context, candidates, rejected) => _GapButton(
                  size: _markerSize,
                  highlighted: candidates.isNotEmpty,
                  onTap: onAddDecorationAt == null
                      ? null
                      : () => onAddDecorationAt!(
                          positionForInsert(entries, m.gapIndex),
                        ),
                ),
              ),
            ),
        ],
      );
    }

    return ShelfLedgeBar(
      boardColorHex: boardColorHex,
      rowHeight: stripHeight,
      lightingStyle: lightingStyle,
      overlay: overlay,
      child: Stack(clipBehavior: Clip.none, children: items),
    );
  }

  bool _canMove(List<ShelfEntry> entries, ShelfDecoration deco, int gap) {
    if (!decorations.any((d) => d.id == deco.id)) return false;
    return positionForMove(entries, deco.id, gap) != null;
  }

  void _move(List<ShelfEntry> entries, ShelfDecoration deco, int gap) {
    final position = positionForMove(entries, deco.id, gap);
    if (position == null) return;
    onMoveDecoration?.call(deco, position);
  }
}

class _DecorationItem extends StatelessWidget {
  const _DecorationItem({
    required this.decoration,
    required this.box,
    required this.hitPadding,
    required this.editMode,
    this.onTap,
    this.onRemove,
  });

  final ShelfDecoration decoration;
  final ({double width, double height}) box;
  final double hitPadding;
  final bool editMode;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = ReadlogCatalogs.decorationByKey(decoration.itemKey);
    final glyph = DecorationGlyph(
      item: item,
      size: box.width,
      height: box.height,
    );
    final body = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: box.width + hitPadding * 2,
        // Espacio arriba para la ✕ del modo edición.
        height: box.height + 10,
        child: Stack(
          children: [
            Align(alignment: Alignment.bottomCenter, child: glyph),
            if (editMode)
              Positioned(
                top: 0,
                right: 0,
                child: _RemoveBadge(
                  tooltip: l10n.removeDecoration,
                  onTap: onRemove,
                ),
              ),
          ],
        ),
      ),
    );
    // El Tooltip va por fuera: así la pulsación larga del arrastre (más
    // interna) gana al Tooltip en pantallas táctiles.
    return Tooltip(
      message: l10n.decorationEditTooltip(item?.label ?? l10n.decoration),
      child: editMode
          ? LongPressDraggable<ShelfDecoration>(
              data: decoration,
              dragAnchorStrategy: (draggable, context, position) =>
                  Offset(box.width / 2, box.height / 2),
              feedback: Material(
                type: MaterialType.transparency,
                child: Opacity(
                  opacity: 0.92,
                  child: SizedBox(
                    width: box.width,
                    height: box.height,
                    child: glyph,
                  ),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.25, child: body),
              child: body,
            )
          : body,
    );
  }
}

class _RemoveBadge extends StatelessWidget {
  const _RemoveBadge({required this.tooltip, this.onTap});

  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Color(0xFFE5383B),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
        ),
      ),
    );
  }
}

class _GapButton extends StatelessWidget {
  const _GapButton({
    required this.size,
    required this.highlighted,
    this.onTap,
  });

  final double size;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: context.l10n.shelfDecorationTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: highlighted
                ? accent
                : Colors.black.withValues(alpha: 0.55),
            border: Border.all(
              color: highlighted ? accent : Colors.white70,
              width: 1.4,
            ),
          ),
          child: const Icon(Icons.add_rounded, size: 15, color: Colors.white),
        ),
      ),
    );
  }
}
