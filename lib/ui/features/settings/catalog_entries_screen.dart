import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_search_index.dart';

enum CatalogEntryKind { genre, tag }

class CatalogEntriesSettingsScreen extends StatefulWidget {
  const CatalogEntriesSettingsScreen({
    super.key,
    required this.repository,
    required this.kind,
  });

  final ReadlogRepository repository;
  final CatalogEntryKind kind;

  @override
  State<CatalogEntriesSettingsScreen> createState() =>
      _CatalogEntriesSettingsScreenState();
}

class _CatalogEntriesSettingsScreenState
    extends State<CatalogEntriesSettingsScreen> {
  final Set<String> _selected = {};

  bool get _isSelecting => _selected.isNotEmpty;

  List<String> _entries() => widget.kind == CatalogEntryKind.genre
      ? widget.repository.genresCatalog
      : widget.repository.tagsCatalog;

  int _bookCountFor(String name) => widget.kind == CatalogEntryKind.genre
      ? widget.repository.books.where((b) => b.genres.contains(name)).length
      : widget.repository.books.where((b) => b.tags.contains(name)).length;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final l10n = context.l10n;
        final entries = _entries();
        final isTag = widget.kind == CatalogEntryKind.tag;
        final title = isTag ? l10n.tags : l10n.genres;

        // Prune any selected names that were deleted externally.
        _selected.retainWhere(entries.contains);

        return Scaffold(
          appBar: _isSelecting
              ? AppBar(
                  leading: IconButton(
                    tooltip: l10n.cancel,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(_selected.clear),
                  ),
                  title: Text(l10n.catalogSelectedCount(_selected.length)),
                  actions: [
                    IconButton(
                      tooltip: l10n.catalogSelectAll,
                      icon: const Icon(Icons.select_all_rounded),
                      onPressed: () => setState(() {
                        if (_selected.length == entries.length) {
                          _selected.clear();
                        } else {
                          _selected
                            ..clear()
                            ..addAll(entries);
                        }
                      }),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => _deleteSelected(),
                    ),
                  ],
                )
              : AppBar(
                  title: Text(title),
                  actions: [
                    IconButton(
                      tooltip: l10n.add,
                      onPressed: _createEntry,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
          body: entries.isEmpty
              ? _buildEmptyState(context, isTag)
              : ReorderableListView.builder(
                  key: ValueKey('${widget.kind.name}-settings-list'),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: entries.length,
                  onReorder: (oldIndex, newIndex) async {
                    if (newIndex > oldIndex) newIndex--;
                    final reordered = List<String>.of(entries);
                    final moved = reordered.removeAt(oldIndex);
                    reordered.insert(newIndex, moved);
                    if (widget.kind == CatalogEntryKind.genre) {
                      await widget.repository.reorderGenres(reordered);
                    } else {
                      await widget.repository.reorderTags(reordered);
                    }
                  },
                  itemBuilder: (context, index) {
                    final name = entries[index];
                    final selected = _selected.contains(name);
                    final count = _bookCountFor(name);
                    return ListTile(
                      key: ValueKey('${widget.kind.name}:$name'),
                      selected: selected,
                      leading: _isSelecting
                          ? Checkbox(
                              value: selected,
                              onChanged: (_) => _toggleSelection(name),
                            )
                          : Icon(
                              Icons.drag_handle_rounded,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      title: Text(name),
                      subtitle: Text(l10n.catalogBookCount(count)),
                      onTap: _isSelecting
                          ? () => _toggleSelection(name)
                          : null,
                      onLongPress: () => _toggleSelection(name),
                      trailing: _isSelecting
                          ? null
                          : PopupMenuButton<_EntryAction>(
                              onSelected: (action) {
                                if (action == _EntryAction.rename) {
                                  _renameEntry(name);
                                } else {
                                  _deleteSingle(name);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: _EntryAction.rename,
                                  child: Text(l10n.renameAction),
                                ),
                                PopupMenuItem(
                                  value: _EntryAction.delete,
                                  child: Text(l10n.delete),
                                ),
                              ],
                            ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTag) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isTag ? Icons.label_outline_rounded : Icons.category_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              isTag ? l10n.emptyTagsTitle : l10n.emptyGenresTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (isTag) ...[
              const SizedBox(height: 8),
              Text(
                l10n.emptyTagsSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _createEntry,
              icon: const Icon(Icons.add_rounded),
              label: Text(isTag ? l10n.addTagButton : l10n.addGenreButton),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleSelection(String name) {
    setState(() {
      if (!_selected.add(name)) {
        _selected.remove(name);
      }
    });
  }

  Future<String?> _editName({String? currentName}) async {
    var value = currentName ?? '';
    final l10n = context.l10n;
    final title = widget.kind == CatalogEntryKind.genre
        ? (currentName == null ? l10n.newGenreName : l10n.renameGenreTitle)
        : (currentName == null ? l10n.newTagName : l10n.renameTagTitle);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: currentName,
          autofocus: true,
          decoration: InputDecoration(labelText: title),
          onChanged: (next) => value = next,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, value.trim()),
            child: Text(dialogContext.l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _createEntry() async {
    final name = await _editName();
    if (name == null || name.trim().isEmpty) return;
    final clean = name.trim();
    final normalizedCandidate = normalizeSearchText(clean);
    final duplicate = _entries()
        .where((e) => normalizeSearchText(e) == normalizedCandidate)
        .firstOrNull;
    if (duplicate != null && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.catalogDuplicateTitle),
          content: Text(
            dialogContext.l10n.catalogDuplicateBody(duplicate, clean),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogContext.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(dialogContext.l10n.catalogAddAnyway),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    if (widget.kind == CatalogEntryKind.genre) {
      await widget.repository.addCustomGenre(clean);
    } else {
      await widget.repository.addCustomTag(clean);
    }
  }

  Future<void> _renameEntry(String oldName) async {
    final name = await _editName(currentName: oldName);
    if (name == null || name.trim().isEmpty) return;
    if (widget.kind == CatalogEntryKind.genre) {
      await widget.repository.renameGenre(oldName, name);
    } else {
      await widget.repository.renameTag(oldName, name);
    }
  }

  Future<void> _deleteSingle(String name) async {
    final count = _bookCountFor(name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.delete),
        content: Text(
          dialogContext.l10n.deleteCatalogConfirmation(name, count),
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
    if (confirmed != true) return;
    if (widget.kind == CatalogEntryKind.genre) {
      await widget.repository.deleteGenre(name);
    } else {
      await widget.repository.deleteTag(name);
    }
  }

  Future<void> _deleteSelected() async {
    final toDelete = _selected.toList();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.delete),
        content: Text(
          dialogContext.l10n.catalogDeleteSelectedConfirm(toDelete.length),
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
    if (confirmed != true) return;
    for (final name in toDelete) {
      if (widget.kind == CatalogEntryKind.genre) {
        await widget.repository.deleteGenre(name);
      } else {
        await widget.repository.deleteTag(name);
      }
    }
    if (mounted) {
      setState(_selected.clear);
    }
  }
}

enum _EntryAction { rename, delete }
