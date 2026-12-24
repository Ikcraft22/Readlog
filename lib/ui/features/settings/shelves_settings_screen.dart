import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/shelf.dart';
import '../../../l10n/context_localizations.dart';

/// Curated Material icons available for shelf customization.
const kShelfIcons = <String, IconData>{
  'auto_stories': Icons.auto_stories_rounded,
  'menu_book': Icons.menu_book_rounded,
  'bookmark': Icons.bookmark_rounded,
  'favorite': Icons.favorite_rounded,
  'star': Icons.star_rounded,
  'local_library': Icons.local_library_rounded,
  'collections_bookmark': Icons.collections_bookmark_rounded,
  'shelves': Icons.shelves,
  'coffee': Icons.coffee_rounded,
  'nights_stay': Icons.nights_stay_rounded,
  'wb_sunny': Icons.wb_sunny_rounded,
  'explore': Icons.explore_rounded,
  'history_edu': Icons.history_edu_rounded,
  'science': Icons.science_rounded,
  'psychology': Icons.psychology_rounded,
  'pause_circle': Icons.pause_circle_rounded,
};

/// Curated color palette for shelf customization.
const kShelfColors = <int>[
  0xFF6C8EF5,
  0xFF4CAF50,
  0xFFFF9800,
  0xFFE91E63,
  0xFF9C27B0,
  0xFF00BCD4,
  0xFF795548,
  0xFF607D8B,
  0xFFF44336,
  0xFF3F51B5,
  0xFF009688,
  0xFFFFC107,
];

IconData shelfIconFromKey(String key) =>
    kShelfIcons[key] ?? Icons.auto_stories_rounded;

enum _ShelfSortMode { manual, alphaAsc, alphaDesc, bookCount }

class ShelvesSettingsScreen extends StatefulWidget {
  const ShelvesSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ShelvesSettingsScreen> createState() => _ShelvesSettingsScreenState();
}

class _ShelvesSettingsScreenState extends State<ShelvesSettingsScreen> {
  _ShelfSortMode _sortMode = _ShelfSortMode.manual;
  bool _onlyWithBooks = false;

  List<Shelf> _sortedShelves() {
    var shelves = List<Shelf>.of(widget.repository.shelves);
    if (_onlyWithBooks) {
      shelves = shelves
          .where((s) => widget.repository.booksForShelf(s.id).isNotEmpty)
          .toList();
    }
    switch (_sortMode) {
      case _ShelfSortMode.manual:
        return shelves;
      case _ShelfSortMode.alphaAsc:
        shelves.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case _ShelfSortMode.alphaDesc:
        shelves.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case _ShelfSortMode.bookCount:
        shelves.sort((a, b) {
          final countA = widget.repository.booksForShelf(a.id).length;
          final countB = widget.repository.booksForShelf(b.id).length;
          return countB.compareTo(countA);
        });
    }
    return shelves;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final l10n = context.l10n;
        final shelves = _sortedShelves();

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.shelves),
            actions: [
              PopupMenuButton<_ShelfSortMode>(
                tooltip: l10n.shelfSortTooltip,
                icon: const Icon(Icons.sort_rounded),
                initialValue: _sortMode,
                onSelected: (mode) async {
                  setState(() => _sortMode = mode);
                  if (mode != _ShelfSortMode.manual) {
                    final sorted = _sortedShelves();
                    await widget.repository.reorderShelves(sorted);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ShelfSortMode.manual,
                    child: Text(l10n.shelfSortManual),
                  ),
                  PopupMenuItem(
                    value: _ShelfSortMode.alphaAsc,
                    child: Text(l10n.shelfSortAlphaAsc),
                  ),
                  PopupMenuItem(
                    value: _ShelfSortMode.alphaDesc,
                    child: Text(l10n.shelfSortAlphaDesc),
                  ),
                  PopupMenuItem(
                    value: _ShelfSortMode.bookCount,
                    child: Text(l10n.shelfSortBookCount),
                  ),
                ],
              ),
              IconButton(
                tooltip: l10n.add,
                onPressed: () => _openShelfEditor(),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.shelfOnlyWithBooks),
                      selected: _onlyWithBooks,
                      onSelected: (value) =>
                          setState(() => _onlyWithBooks = value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  key: const ValueKey('shelves-settings-list'),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: shelves.length,
                  onReorder: (oldIndex, newIndex) async {
                    if (newIndex > oldIndex) newIndex--;
                    final reordered = List<Shelf>.of(shelves);
                    final shelf = reordered.removeAt(oldIndex);
                    reordered.insert(newIndex, shelf);
                    setState(() => _sortMode = _ShelfSortMode.manual);
                    await widget.repository.reorderShelves(reordered);
                  },
                  itemBuilder: (context, index) {
                    final shelf = shelves[index];
                    final books = widget.repository.booksForShelf(shelf.id);
                    final bookCount = books.length;
                    final countLabel = l10n.catalogBookCount(bookCount);
                    final subtitleText = shelf.isHidden
                        ? '$countLabel · ${l10n.shelfHiddenStatus}'
                        : countLabel;
                    final color = Color(shelf.colorHex);
                    final showReadingBar =
                        shelf.slug == ShelfSlug.reading && books.isNotEmpty;
                    final avgProgress = showReadingBar
                        ? books
                                  .map(
                                    (b) => (b.pageCount != null &&
                                            b.pageCount! > 0)
                                        ? (b.currentPage / b.pageCount!).clamp(
                                            0.0,
                                            1.0,
                                          )
                                        : 0.0,
                                  )
                                  .reduce((a, b) => a + b) /
                              books.length
                        : 0.0;

                    return ListTile(
                      key: ValueKey(shelf.id),
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.16),
                        foregroundColor: color,
                        child: Icon(shelfIconFromKey(shelf.iconKey)),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              shelf.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (shelf.isSystem) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                l10n.shelfSystemBadge,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(subtitleText),
                          if (showReadingBar) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: avgProgress,
                                      minHeight: 5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.shelfReadingProgress(
                                    (avgProgress * 100).round(),
                                  ),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: shelf.isHidden
                                ? l10n.showShelf
                                : l10n.hideShelf,
                            onPressed: () => widget.repository.upsertShelf(
                              shelf.copyWith(isHidden: !shelf.isHidden),
                            ),
                            icon: Icon(
                              shelf.isHidden
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                          PopupMenuButton<_ShelfAction>(
                            onSelected: (action) {
                              if (action == _ShelfAction.edit) {
                                _openShelfEditor(existing: shelf);
                              } else {
                                _deleteShelf(shelf);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: _ShelfAction.edit,
                                child: Text(l10n.editAction),
                              ),
                              PopupMenuItem(
                                value: _ShelfAction.delete,
                                enabled: !shelf.isSystem,
                                child: Row(
                                  children: [
                                    Text(l10n.delete),
                                    if (shelf.isSystem) ...[
                                      const SizedBox(width: 6),
                                      const Icon(Icons.lock_outline, size: 16),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openShelfEditor({Shelf? existing}) async {
    final result = await showDialog<_ShelfDraft>(
      context: context,
      builder: (_) => _ShelfEditorDialog(existing: existing),
    );
    if (result == null || result.name.trim().isEmpty) return;
    if (existing == null) {
      await widget.repository.createCustomShelf(
        result.name.trim(),
        iconKey: result.iconKey,
        colorHex: result.colorHex,
      );
    } else {
      await widget.repository.upsertShelf(
        existing.copyWith(
          name: result.name.trim(),
          iconKey: result.iconKey,
          colorHex: result.colorHex,
        ),
      );
    }
  }

  Future<void> _deleteShelf(Shelf shelf) async {
    final bookCount = widget.repository.booksForShelf(shelf.id).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.delete),
        content: Text(
          dialogContext.l10n.deleteShelfConfirmation(shelf.name, bookCount),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.repository.deleteShelf(shelf);
  }
}

enum _ShelfAction { edit, delete }

class _ShelfDraft {
  const _ShelfDraft({
    required this.name,
    required this.iconKey,
    required this.colorHex,
  });

  final String name;
  final String iconKey;
  final int colorHex;
}

class _ShelfEditorDialog extends StatefulWidget {
  const _ShelfEditorDialog({this.existing});

  final Shelf? existing;

  @override
  State<_ShelfEditorDialog> createState() => _ShelfEditorDialogState();
}

class _ShelfEditorDialogState extends State<_ShelfEditorDialog> {
  late String _name;
  late String _iconKey;
  late int _colorHex;

  @override
  void initState() {
    super.initState();
    _name = widget.existing?.name ?? '';
    _iconKey = widget.existing?.iconKey ?? 'auto_stories';
    _colorHex = widget.existing?.colorHex ?? kShelfColors.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = widget.existing == null
        ? l10n.newShelfTitle
        : l10n.editShelfTitle;

    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.newShelfName),
              onChanged: (value) => _name = value,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.shelfIconLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kShelfIcons.entries.map((entry) {
                final selected = entry.key == _iconKey;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _iconKey = entry.key),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? Color(_colorHex).withValues(alpha: 0.2)
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(color: Color(_colorHex), width: 2)
                          : null,
                    ),
                    child: Icon(
                      entry.value,
                      color: selected ? Color(_colorHex) : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.shelfColorLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kShelfColors.map((hex) {
                final selected = hex == _colorHex;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _colorHex = hex),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(hex),
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 2.5,
                            )
                          : null,
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _ShelfDraft(name: _name, iconKey: _iconKey, colorHex: _colorHex),
          ),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
