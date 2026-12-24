import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/book_cover_widget.dart';
import '../../core/widgets/book_list_tile.dart';
import '../../core/widgets/shelf_rows.dart';

/// Vista previa viva de «Estantería y visualización»: replica una estantería
/// real de la biblioteca (la primera con libros) con los ajustes actuales.
/// Si ninguna estantería tiene libros, usa unos cuantos de muestra con
/// estados variados (progreso, valoración, favorito y meta).
class ShelfDisplayPreview extends StatelessWidget {
  const ShelfDisplayPreview({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final shelf = _previewShelf(repository);
        final realBooks = shelf == null
            ? const <Book>[]
            : repository.booksForShelf(shelf.id);
        final useSamples = realBooks.isEmpty;
        final entries = useSamples
            ? _sampleEntries(shelf?.slug ?? ShelfSlug.reading)
            : [
                for (final book in realBooks)
                  _PreviewEntry(
                    book: book,
                    slug: shelf!.slug,
                    inGoal: repository.goals
                        .expand((g) => g.selectedBookIds)
                        .contains(book.id),
                  ),
              ];
        final decorations = shelf == null
            ? const <ShelfDecoration>[]
            : repository.decorations
                  .where((d) => d.shelfId == shelf.id)
                  .toList();
        final accent = settings.showShelfColors
            ? Color(shelf?.colorHex ?? 0xFF6C8EF5)
            : Theme.of(context).colorScheme.primary;
        final iconData =
            ReadlogCatalogs.shelfIcons[shelf?.iconKey ?? 'auto_stories'] ??
            Icons.auto_stories_rounded;

        return ShelfWallBackdrop(
          wallStyle: settings.shelfWallStyle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(iconData, color: accent, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      shelf?.name ?? context.l10n.library,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (settings.showShelfBookCount) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${entries.length}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              if (settings.layoutMode == ShelfLayoutMode.list)
                for (final entry in entries.take(5))
                  BookListTile(
                    book: entry.book,
                    shelfName: shelf?.name ?? context.l10n.library,
                    isSelected: false,
                    selectionMode: false,
                    onTap: () {},
                  )
              else
                ShelfRows(
                  boardColorHex: ReadlogCatalogs.resolveBoardColorHex(
                    settings.shelfWoodStyle,
                    shelf?.shelfBoardColorHex ?? 0xFF3E2C22,
                  ),
                  rowHeight: settings.bookHeight.height + 16,
                  bookGap: settings.shelfSpacing.gap,
                  lightingStyle: settings.shelfLighting,
                  decorations: decorations,
                  books: [
                    for (final entry in entries) _bookEntry(entry, settings),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  /// Primera estantería con libros; si ninguna tiene, la primera disponible.
  static Shelf? _previewShelf(ReadlogRepository repository) {
    if (repository.shelves.isEmpty) return null;
    for (final shelf in repository.shelves) {
      if (repository.booksForShelf(shelf.id).isNotEmpty) return shelf;
    }
    return repository.shelves.first;
  }

  static ShelfBookEntry _bookEntry(_PreviewEntry entry, AppSettings settings) {
    final tile = BookShelfItemTile(
      book: entry.book,
      shelfSlug: entry.slug,
      settings: settings,
      isInGoal: entry.inGoal,
      onTap: () {},
    );
    return ShelfBookEntry(id: entry.book.id, width: tile.width, child: tile);
  }
}

class _PreviewEntry {
  const _PreviewEntry({
    required this.book,
    required this.slug,
    required this.inGoal,
  });

  final Book book;
  final ShelfSlug slug;
  final bool inGoal;
}

/// Libros de muestra con estados variados para que todos los indicadores se
/// puedan ver aunque la biblioteca esté vacía. Cada uno usa el estante que
/// muestra su estado (progreso en «Leyendo», valoración en «Terminado»…).
List<_PreviewEntry> _sampleEntries(ShelfSlug fallbackSlug) {
  final now = DateTime.utc(2026, 1, 1);
  Book sample(
    String id,
    String title,
    String author,
    int pages,
    int currentPage,
    int color, {
    double? rating,
    bool favorite = false,
  }) => Book(
    id: id,
    title: title,
    authors: [author],
    pageCount: pages,
    currentPage: currentPage,
    rating: rating,
    isFavorite: favorite,
    spineColorHex: color,
    shelfId: 'preview',
    createdAt: now,
    updatedAt: now,
  );

  return [
    _PreviewEntry(
      book: sample(
        'preview-reading',
        'El jardín de los libros',
        'Muestra Autora',
        280,
        126,
        0xFF2F5D50,
        favorite: true,
      ),
      slug: ShelfSlug.reading,
      inGoal: true,
    ),
    _PreviewEntry(
      book: sample(
        'preview-finished',
        'Marea alta',
        'Autor Ejemplo',
        410,
        410,
        0xFF7A4A2B,
        rating: 4.5,
      ),
      slug: ShelfSlug.finished,
      inGoal: false,
    ),
    _PreviewEntry(
      book: sample(
        'preview-toread',
        'El último tren',
        'Otra Autora',
        200,
        60,
        0xFF3D4A6B,
      ),
      slug: ShelfSlug.toRead,
      inGoal: false,
    ),
    _PreviewEntry(
      book: sample(
        'preview-abandoned',
        'Cartas sin enviar',
        'Nombre Apellido',
        350,
        90,
        0xFF6B3A4A,
      ),
      slug: ShelfSlug.abandoned,
      inGoal: false,
    ),
    _PreviewEntry(
      book: sample(
        'preview-plain-1',
        'Silencios de papel',
        'Autora Varias',
        240,
        0,
        0xFF4A5D3A,
      ),
      slug: fallbackSlug,
      inGoal: false,
    ),
    _PreviewEntry(
      book: sample(
        'preview-plain-2',
        'La casa de los mapas',
        'Autor Varios',
        300,
        0,
        0xFF5D4A3A,
      ),
      slug: fallbackSlug,
      inGoal: false,
    ),
  ];
}
