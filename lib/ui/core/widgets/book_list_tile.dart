import 'package:flutter/material.dart';

import '../../../domain/models/book.dart';
import '../../../l10n/context_localizations.dart';
import 'book_cover_widget.dart';

/// Fila de un libro en el modo lista de la estantería. La comparten la
/// Biblioteca y la vista previa de «Estantería y visualización».
class BookListTile extends StatelessWidget {
  const BookListTile({
    super.key,
    required this.book,
    required this.shelfName,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    this.onLongPress,
  });

  final Book book;
  final String shelfName;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        selected: isSelected,
        leading: BookCoverThumbnail(book: book, width: 56, height: 84),
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.primaryAuthor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Wrap(
              spacing: 4,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(context.l10n.bookListStatus(shelfName)),
                ),
                for (final genre in book.genres)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(context.l10n.bookListGenre(genre)),
                  ),
                if (book.pageCount != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(context.l10n.pageAbbreviation(book.pageCount!)),
                  ),
              ],
            ),
          ],
        ),
        trailing: selectionMode
            ? Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
              )
            : (book.rating != null && book.rating! > 0)
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Color(0xFFFFB703),
                  ),
                  const SizedBox(width: 2),
                  Text(book.rating!.toStringAsFixed(1)),
                ],
              )
            : null,
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
