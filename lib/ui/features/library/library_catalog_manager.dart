import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/shelf.dart';
import '../../../l10n/context_localizations.dart';
import '../settings/catalog_entries_screen.dart';
import '../settings/shelves_settings_screen.dart';

class LibraryCatalogManager extends StatefulWidget {
  const LibraryCatalogManager({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<LibraryCatalogManager> createState() => _LibraryCatalogManagerState();
}

class _LibraryCatalogManagerState extends State<LibraryCatalogManager>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  var _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_updateSelectedTab);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_updateSelectedTab)
      ..dispose();
    super.dispose();
  }

  void _updateSelectedTab() {
    if (_selectedTab != _tabController.index) {
      setState(() => _selectedTab = _tabController.index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final l10n = context.l10n;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.libraryCatalogsTitle),
            actions: [
              IconButton(
                tooltip: l10n.openDedicatedCatalogs,
                onPressed: _openDedicatedScreen,
                icon: const Icon(Icons.open_in_new_rounded),
              ),
              IconButton(
                tooltip: l10n.add,
                onPressed: _createEntry,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: l10n.shelvesTab),
                Tab(text: l10n.genresTab),
                Tab(text: l10n.tagsTab),
              ],
            ),
          ),
          body: IndexedStack(
            index: _selectedTab,
            children: [
              _buildShelves(context),
              _buildCatalogEntries(
                context,
                widget.repository.genresCatalog,
                _CatalogKind.genre,
              ),
              _buildCatalogEntries(
                context,
                widget.repository.tagsCatalog,
                _CatalogKind.tag,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShelves(BuildContext context) {
    final shelves = widget.repository.shelves;
    if (shelves.isEmpty) return const SizedBox.shrink();
    return ReorderableListView.builder(
      key: const ValueKey('shelf-catalog-list'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: shelves.length,
      onReorderItem: (oldIndex, newIndex) async {
        final reordered = List<Shelf>.of(shelves);
        final shelf = reordered.removeAt(oldIndex);
        reordered.insert(newIndex, shelf);
        await widget.repository.reorderShelves(reordered);
      },
      itemBuilder: (context, index) {
        final shelf = shelves[index];
        final l10n = context.l10n;
        return ListTile(
          key: ValueKey(shelf.id),
          leading: Icon(
            Icons.drag_handle_rounded,
            color: Theme.of(context).colorScheme.outline,
          ),
          title: Text(shelf.name),
          subtitle: shelf.isHidden ? Text(l10n.shelfHiddenStatus) : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: shelf.isHidden ? l10n.showShelf : l10n.hideShelf,
                onPressed: () => widget.repository.upsertShelf(
                  shelf.copyWith(isHidden: !shelf.isHidden),
                ),
                icon: Icon(
                  shelf.isHidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              PopupMenuButton<_CatalogAction>(
                onSelected: (action) {
                  if (action == _CatalogAction.rename) {
                    _renameShelf(shelf);
                  } else {
                    _deleteShelf(shelf);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _CatalogAction.rename,
                    child: Text(l10n.renameAction),
                  ),
                  PopupMenuItem(
                    value: _CatalogAction.delete,
                    enabled: !shelf.isSystem,
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCatalogEntries(
    BuildContext context,
    List<String> entries,
    _CatalogKind kind,
  ) {
    return ListView.builder(
      key: ValueKey('${kind.name}-catalog-list'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final name = entries[index];
        return ListTile(
          key: ValueKey('${kind.name}:$name'),
          title: Text(name),
          trailing: PopupMenuButton<_CatalogAction>(
            onSelected: (action) {
              if (action == _CatalogAction.rename) {
                _renameCatalogEntry(kind, name);
              } else {
                _deleteCatalogEntry(kind, name);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _CatalogAction.rename,
                child: Text(context.l10n.renameAction),
              ),
              PopupMenuItem(
                value: _CatalogAction.delete,
                child: Text(context.l10n.delete),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openDedicatedScreen() {
    final screen = switch (_CatalogKind.values[_selectedTab]) {
      _CatalogKind.shelf => ShelvesSettingsScreen(
        repository: widget.repository,
      ),
      _CatalogKind.genre => CatalogEntriesSettingsScreen(
        repository: widget.repository,
        kind: CatalogEntryKind.genre,
      ),
      _CatalogKind.tag => CatalogEntriesSettingsScreen(
        repository: widget.repository,
        kind: CatalogEntryKind.tag,
      ),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _createEntry() async {
    final kind = _CatalogKind.values[_selectedTab];
    final name = await _editName(kind);
    if (name == null || name.trim().isEmpty) return;
    switch (kind) {
      case _CatalogKind.shelf:
        await widget.repository.createCustomShelf(name);
      case _CatalogKind.genre:
        await widget.repository.addCustomGenre(name);
      case _CatalogKind.tag:
        await widget.repository.addCustomTag(name);
    }
  }

  Future<String?> _editName(_CatalogKind kind, {String? currentName}) async {
    var value = currentName ?? '';
    final title = switch (kind) {
      _CatalogKind.shelf =>
        currentName == null
            ? context.l10n.newShelfName
            : context.l10n.renameShelfTitle,
      _CatalogKind.genre =>
        currentName == null
            ? context.l10n.newGenreName
            : context.l10n.renameGenreTitle,
      _CatalogKind.tag =>
        currentName == null
            ? context.l10n.newTagName
            : context.l10n.renameTagTitle,
    };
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

  Future<void> _renameShelf(Shelf shelf) async {
    final name = await _editName(_CatalogKind.shelf, currentName: shelf.name);
    if (name == null || name.trim().isEmpty) return;
    await widget.repository.upsertShelf(shelf.copyWith(name: name.trim()));
  }

  Future<void> _renameCatalogEntry(_CatalogKind kind, String oldName) async {
    final name = await _editName(kind, currentName: oldName);
    if (name == null || name.trim().isEmpty) return;
    switch (kind) {
      case _CatalogKind.shelf:
        throw StateError('Shelves are managed separately');
      case _CatalogKind.genre:
        await widget.repository.renameGenre(oldName, name);
      case _CatalogKind.tag:
        await widget.repository.renameTag(oldName, name);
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

  Future<void> _deleteCatalogEntry(_CatalogKind kind, String name) async {
    final bookCount = switch (kind) {
      _CatalogKind.shelf => 0,
      _CatalogKind.genre =>
        widget.repository.books
            .where((book) => book.genres.contains(name))
            .length,
      _CatalogKind.tag =>
        widget.repository.books
            .where((book) => book.tags.contains(name))
            .length,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.delete),
        content: Text(
          dialogContext.l10n.deleteCatalogConfirmation(name, bookCount),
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
    switch (kind) {
      case _CatalogKind.shelf:
        throw StateError('Shelves are managed separately');
      case _CatalogKind.genre:
        await widget.repository.deleteGenre(name);
      case _CatalogKind.tag:
        await widget.repository.deleteTag(name);
    }
  }
}

enum _CatalogKind { shelf, genre, tag }

enum _CatalogAction { rename, delete }
