import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../core/widgets/color_filter_bar.dart';
import '../../core/widgets/book_cover_widget.dart';
import '../../core/widgets/shelf_rows.dart';
import '../../core/widgets/shelf_style_controls.dart';
import '../../../l10n/context_localizations.dart';
import '../add_book/add_book_screens.dart';
import 'library_catalog_manager.dart';
import 'library_tidy_screen.dart';
import 'library_view_model.dart';

/// Ancho máximo de la columna de estantes: en pantallas anchas (escritorio,
/// tablet) el estante no se estira de lado a lado, queda centrado.
const double kShelfColumnMaxWidth = 1200;

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final LibraryViewModel _vm;
  bool _searching = false;
  bool _cornerEdit = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = LibraryViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.repository, _vm]),
      builder: (context, _) {
        final repo = widget.repository;
        final settings = repo.settings;
        final shelves = _vm.visibleShelves();
        final goalBookIds = repo.goals.expand((g) => g.selectedBookIds).toSet();

        final showAllMerged =
            _searching ||
            !_vm.filter.isEmpty ||
            _vm.colorGroups.isNotEmpty ||
            _vm.searchQuery.isNotEmpty;
        final allFiltered = _vm.filterAndSortBooks(repo.books);

        return Scaffold(
          appBar: AppBar(
            title: _searching
                ? TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: context.l10n.searchBooksHint,
                      border: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: _vm.setSearchQuery,
                  )
                : Text(context.l10n.library),
            actions: [
              if (_vm.selectionMode) ...[
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      context.l10n.selectedCount(_vm.selectedBookIds.length),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.selectAll,
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => _vm.selectAllVisible(allFiltered),
                ),
                IconButton(
                  tooltip: context.l10n.cancelSelection,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _vm.exitSelectionMode,
                ),
              ] else ...[
                IconButton(
                  tooltip: _searching
                      ? context.l10n.closeSearch
                      : context.l10n.searchInBooks,
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                  ),
                  onPressed: () {
                    setState(() {
                      _searching = !_searching;
                      if (!_searching) {
                        _searchCtrl.clear();
                        _vm.setSearchQuery('');
                      }
                    });
                  },
                ),
                IconButton(
                  tooltip: context.l10n.sortAndFilter,
                  icon: Badge(
                    isLabelVisible: !_vm.filter.isEmpty,
                    child: const Icon(Icons.tune_rounded),
                  ),
                  onPressed: () => _openSortAndFilterSheet(context),
                ),
                PopupMenuButton<String>(
                  tooltip: context.l10n.moreOptions,
                  onSelected: (value) {
                    if (value == 'select') {
                      _vm.enterSelectionMode();
                    } else if (value == 'appearance') {
                      _openShelfAppearanceSheet(context);
                    } else if (value == 'new_shelf') {
                      _createCustomShelf(context);
                    } else if (value == 'manage_library_data') {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LibraryCatalogManager(
                            repository: widget.repository,
                          ),
                        ),
                      );
                    } else if (value == 'tidy_library') {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LibraryTidyScreen(repository: widget.repository),
                        ),
                      );
                    } else if (value == 'series') {
                      context.push('/library/series');
                    } else if (value == 'quotes') {
                      context.push('/library/quotes');
                    } else if (value == 'purchases') {
                      context.push('/library/purchases');
                    }
                  },
                  itemBuilder: (menuContext) => [
                    PopupMenuItem(
                      value: 'select',
                      child: ListTile(
                        leading: Icon(Icons.checklist_rounded),
                        title: Text(menuContext.l10n.selectBooks),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'appearance',
                      child: ListTile(
                        leading: Icon(Icons.view_quilt_rounded),
                        title: Text(menuContext.l10n.shelvesAndDisplay),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'new_shelf',
                      child: ListTile(
                        leading: Icon(Icons.create_new_folder_outlined),
                        title: Text(menuContext.l10n.newShelf),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'manage_library_data',
                      child: ListTile(
                        leading: Icon(Icons.tune_rounded),
                        title: Text(menuContext.l10n.manageLibraryData),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'tidy_library',
                      child: ListTile(
                        leading: Icon(Icons.auto_fix_high_rounded),
                        title: Text(menuContext.l10n.tidyLibraryMenu),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'series',
                      child: ListTile(
                        leading: Icon(Icons.collections_bookmark_outlined),
                        title: Text(menuContext.l10n.series),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'quotes',
                      child: ListTile(
                        leading: Icon(Icons.format_quote_rounded),
                        title: Text(menuContext.l10n.quotesAndNotes),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'purchases',
                      child: ListTile(
                        leading: Icon(Icons.receipt_long_outlined),
                        title: Text(menuContext.l10n.purchaseRecords),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          body: Column(
            children: [
              if (_cornerEdit &&
                  !showAllMerged &&
                  settings.layoutMode != ShelfLayoutMode.list)
                _CornerEditBanner(
                  onDone: () => setState(() => _cornerEdit = false),
                ),
              // Accesos rápidos a colecciones de Biblioteca y cambio rápido portada/lomo/lista
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ActionChip(
                      avatar: const Icon(
                        Icons.collections_bookmark_outlined,
                        size: 17,
                      ),
                      label: Text(context.l10n.series),
                      onPressed: () => context.push('/library/series'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.format_quote_rounded, size: 17),
                      label: Text(context.l10n.quotesCount(repo.quotes.length)),
                      onPressed: () => context.push('/library/quotes'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.receipt_long_outlined, size: 17),
                      label: Text(
                        context.l10n.purchasesCount(repo.purchases.length),
                      ),
                      onPressed: () => context.push('/library/purchases'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(
                        settings.viewMode == ShelfViewMode.spine3d
                            ? Icons.view_column_rounded
                            : Icons.image_outlined,
                        size: 17,
                      ),
                      label: Text(settings.viewMode.label),
                      selected: settings.viewMode != ShelfViewMode.cover,
                      onSelected: (_) {
                        final next = switch (settings.viewMode) {
                          ShelfViewMode.cover => ShelfViewMode.spine3d,
                          ShelfViewMode.spine3d => ShelfViewMode.mixed,
                          ShelfViewMode.mixed => ShelfViewMode.cover,
                        };
                        repo.updateSettings(settings.copyWith(viewMode: next));
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(
                        settings.layoutMode == ShelfLayoutMode.list
                            ? Icons.view_list_rounded
                            : Icons.shelves,
                        size: 17,
                      ),
                      label: Text(settings.layoutMode.label),
                      selected: settings.layoutMode == ShelfLayoutMode.list,
                      onSelected: (isList) {
                        repo.updateSettings(
                          settings.copyWith(
                            layoutMode: isList
                                ? ShelfLayoutMode.list
                                : ShelfLayoutMode.shelf,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (repo.books.isNotEmpty)
                ColorFilterBar(
                  groups: _vm.availableColorGroups,
                  selected: _vm.colorGroups,
                  onToggle: _vm.toggleColorGroup,
                ),
              Expanded(
                child: _vm.searchError != null
                    ? Center(
                        child: Text(
                          context.l10n.searchIndexError(_vm.searchError!),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _vm.isSearchLoading
                    ? const Center(child: CircularProgressIndicator())
                    : repo.books.isEmpty
                    ? _EmptyLibraryState(
                        onAddBook: () => showAddBookOptionsSheet(context, repo),
                      )
                    : showAllMerged
                    ? _MergedSearchResultsView(
                        books: allFiltered,
                        shelves: repo.shelves,
                        settings: settings,
                        vm: _vm,
                        goalBookIds: goalBookIds,
                      )
                    : ShelfWallBackdrop(
                        wallStyle: settings.shelfWallStyle,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: kShelfColumnMaxWidth,
                            ),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                              itemCount: shelves.length,
                              itemBuilder: (context, idx) {
                                final shelf = shelves[idx];
                                final shelfSort =
                                    shelf.preferredSortCode != null
                                    ? BookSortOption.fromCode(
                                        shelf.preferredSortCode,
                                      )
                                    : null;
                                final shelfBooks = _vm.filterAndSortBooks(
                                  repo.booksForShelf(shelf.id),
                                  overrideSort: shelfSort,
                                );
                                final shelfDecos = repo.decorations
                                    .where((d) => d.shelfId == shelf.id)
                                    .toList();
                                return _ShelfSection(
                                  shelf: shelf,
                                  books: shelfBooks,
                                  decorations: shelfDecos,
                                  settings: settings,
                                  vm: _vm,
                                  goalBookIds: goalBookIds,
                                  onOpenShelf: () => context.push(
                                    '/library/shelf/${shelf.id}',
                                  ),
                                  onShareShelf: () =>
                                      _shareShelf(context, shelf, shelfBooks),
                                  onCustomizeShelf: () =>
                                      _openCustomizeShelfDialog(context, shelf),
                                  onSortShelf: () =>
                                      _openShelfSortDialog(context, shelf),
                                  editMode: _cornerEdit,
                                  onEditCorners: () =>
                                      setState(() => _cornerEdit = true),
                                  onAddDecorationAt: (position) =>
                                      _openAddDecorationSheet(
                                        context,
                                        shelf,
                                        position,
                                      ),
                                  onTapDecoration: (deco) =>
                                      _openEditDecorationSheet(context, deco),
                                  onRemoveDecoration: (deco) => widget
                                      .repository
                                      .deleteDecoration(deco.id),
                                  onMoveDecoration: (deco, position) =>
                                      widget.repository.upsertDecoration(
                                        deco.copyWith(
                                          positionFraction: position,
                                        ),
                                      ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
          bottomNavigationBar: _vm.selectionMode
              ? _buildBatchActionBar(context)
              : null,
        );
      },
    );
  }

  Widget _buildBatchActionBar(BuildContext context) {
    final repo = widget.repository;
    final ids = _vm.selectedBookIds.toList();
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.drive_file_move_outline),
                label: Text(context.l10n.moveShelf),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickShelfForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(context.l10n.format),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickFormatForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.language_rounded),
                label: Text(context.l10n.language),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickLanguageForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.category_outlined),
                label: Text(context.l10n.addGenre),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickGenreForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.label_outline_rounded),
                label: Text(context.l10n.addTag),
                onPressed: ids.isEmpty
                    ? null
                    : () => _addTagForBatch(context, ids),
              ),
              if (_vm.canStackSelected())
                TextButton.icon(
                  icon: const Icon(Icons.layers_rounded),
                  label: Text(context.l10n.stack),
                  onPressed: _vm.stackSelectedBooks,
                ),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                label: Text(
                  context.l10n.delete,
                  style: TextStyle(color: Colors.redAccent),
                ),
                onPressed: ids.isEmpty
                    ? null
                    : () async {
                        await repo.deleteBooks(ids);
                        _vm.exitSelectionMode();
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickShelfForBatch(
    BuildContext context,
    List<String> ids,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(ctx.l10n.moveSelectedBooksTo)),
          for (final s in widget.repository.shelves)
            ListTile(
              leading: Icon(
                ReadlogCatalogs.shelfIcons[s.iconKey] ?? Icons.auto_stories,
                color: Color(s.colorHex),
              ),
              title: Text(s.name),
              onTap: () => Navigator.pop(ctx, s.id),
            ),
        ],
      ),
    );
    if (picked != null) {
      await widget.repository.moveBooksToShelf(ids, picked);
      _vm.exitSelectionMode();
    }
  }

  Future<void> _pickFormatForBatch(
    BuildContext context,
    List<String> ids,
  ) async {
    final picked = await showModalBottomSheet<BookFormat>(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(ctx.l10n.changeFormat)),
          for (final f in BookFormat.values)
            ListTile(title: Text(f.label), onTap: () => Navigator.pop(ctx, f)),
        ],
      ),
    );
    if (picked != null) {
      await widget.repository.batchUpdateBooks(
        ids,
        (b) => b.copyWith(format: picked),
      );
      _vm.exitSelectionMode();
    }
  }

  Future<void> _pickLanguageForBatch(
    BuildContext context,
    List<String> ids,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(ctx.l10n.assignLanguage)),
          for (final e in ReadlogCatalogs.languages.entries)
            ListTile(
              title: Text(e.value),
              onTap: () => Navigator.pop(ctx, e.key),
            ),
        ],
      ),
    );
    if (picked != null) {
      await widget.repository.batchUpdateBooks(
        ids,
        (b) => b.copyWith(languageCode: picked),
      );
      _vm.exitSelectionMode();
    }
  }

  Future<void> _pickGenreForBatch(
    BuildContext context,
    List<String> ids,
  ) async {
    final ctrl = TextEditingController();
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.addGenre),
        content: SizedBox(
          width: 340,
          height: 320,
          child: Column(
            children: [
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  labelText: ctx.l10n.newGenreOptional,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    for (final g in widget.repository.genresCatalog)
                      ListTile(
                        dense: true,
                        title: Text(g),
                        onTap: () => Navigator.pop(ctx, g),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(ctx.l10n.add),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (picked != null && picked.isNotEmpty) {
      await widget.repository.addCustomGenre(picked);
      final norm = ReadlogCatalogs.normalizeGenreName(picked);
      await widget.repository.batchUpdateBooks(
        ids,
        (b) => b.copyWith(genres: {...b.genres, norm}.toList()),
      );
      _vm.exitSelectionMode();
    }
  }

  Future<void> _addTagForBatch(BuildContext context, List<String> ids) async {
    final ctrl = TextEditingController();
    final tag = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.addTag),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: ctx.l10n.tagName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(ctx.l10n.apply),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (tag != null && tag.isNotEmpty) {
      await widget.repository.addCustomTag(tag);
      await widget.repository.batchUpdateBooks(
        ids,
        (b) => b.copyWith(tags: {...b.tags, tag}.toList()),
      );
      _vm.exitSelectionMode();
    }
  }

  Future<void> _shareShelf(
    BuildContext context,
    Shelf shelf,
    List<Book> books,
  ) async {
    final lines = [
      context.l10n.shelfShareTitle(shelf.name, books.length),
      for (final b in books)
        context.l10n.shareShelfBookLine(b.title, b.primaryAuthor),
    ];
    await SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  Future<void> _createCustomShelf(BuildContext context) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.newShelf),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: ctx.l10n.newShelfName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(ctx.l10n.create),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.isNotEmpty) {
      await widget.repository.upsertShelf(
        Shelf(
          id: const Uuid().v4(),
          name: name,
          slug: ShelfSlug.custom,
          sortOrder: widget.repository.shelves.length,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
  }

  Future<void> _openShelfSortDialog(BuildContext context, Shelf shelf) async {
    var selected = shelf.preferredSortCode != null
        ? BookSortOption.fromCode(shelf.preferredSortCode)
        : BookSortOption.manual;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ctx.l10n.sortShelfTitle(shelf.name),
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () =>
                        setModalState(() => selected = BookSortOption.manual),
                    child: Text(ctx.l10n.resetManual),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RadioGroup<BookSortOption>(
                groupValue: selected,
                onChanged: (v) {
                  if (v != null) setModalState(() => selected = v);
                },
                child: ListView(
                  children: [
                    for (final opt in BookSortOption.values)
                      RadioListTile<BookSortOption>(
                        value: opt,
                        title: Text(opt.label),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    await widget.repository.upsertShelf(
                      shelf.copyWith(preferredSortCode: selected.code),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(ctx.l10n.applyOrder),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCustomizeShelfDialog(
    BuildContext context,
    Shelf shelf,
  ) async {
    var iconKey = shelf.iconKey;
    var colorHex = shelf.colorHex;
    var boardColorHex = shelf.shelfBoardColorHex;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ctx.l10n.customizeShelfTitle(shelf.name),
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                // Vista previa
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Color(colorHex).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            ReadlogCatalogs.shelfIcons[iconKey] ??
                                Icons.auto_stories,
                            color: Color(colorHex),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            shelf.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ShelfLedgeBar(
                        boardColorHex: ReadlogCatalogs.resolveBoardColorHex(
                          widget.repository.settings.shelfWoodStyle,
                          boardColorHex,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ctx.l10n.chooseIcon,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in ReadlogCatalogs.shelfIcons.entries)
                      ChoiceChip(
                        label: Icon(entry.value, size: 18),
                        selected: iconKey == entry.key,
                        onSelected: (_) =>
                            setModalState(() => iconKey = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  ctx.l10n.chooseColor,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final hex in ReadlogCatalogs.accentPalette)
                      GestureDetector(
                        onTap: () => setModalState(() => colorHex = hex),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(hex),
                          child: colorHex == hex
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  ctx.l10n.chooseShelfBoardColor,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final hex in ReadlogCatalogs.shelfBoardColors)
                      GestureDetector(
                        onTap: () => setModalState(() => boardColorHex = hex),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(hex),
                          child: boardColorHex == hex
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        setModalState(() {
                          iconKey = 'auto_stories';
                          colorHex = 0xFF6C8EF5;
                          boardColorHex = 0xFF3E2C22;
                        });
                      },
                      child: Text(ctx.l10n.reset),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () async {
                        await widget.repository.upsertShelf(
                          shelf.copyWith(
                            iconKey: iconKey,
                            colorHex: colorHex,
                            shelfBoardColorHex: boardColorHex,
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(ctx.l10n.saveCustomization),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAddDecorationSheet(
    BuildContext context,
    Shelf shelf,
    double position,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (ctx, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              ctx.l10n.bookNooksTitle(shelf.name),
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(ctx.l10n.bookNooksDescription),
            const SizedBox(height: 12),
            for (final cat in ReadlogCatalogs.decorationCategories.entries) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  cat.key,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in cat.value)
                    ActionChip(
                      avatar: DecorationGlyph(item: item, size: 28),
                      label: Text(item.label),
                      onPressed: () async {
                        await widget.repository.upsertDecoration(
                          ShelfDecoration(
                            id: const Uuid().v4(),
                            shelfId: shelf.id,
                            category: cat.key,
                            itemKey: item.key,
                            positionFraction: position,
                            scale: 1.0,
                            updatedAt: DateTime.now().toUtc(),
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openEditDecorationSheet(
    BuildContext context,
    ShelfDecoration deco,
  ) async {
    var scale = deco.scale;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ctx.l10n.editDecoration,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(ctx.l10n.size),
              Slider(
                value: scale,
                min: 0.7,
                max: 2.4,
                onChanged: (v) => setModalState(() => scale = v),
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await widget.repository.deleteDecoration(deco.id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    label: Text(
                      ctx.l10n.remove,
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      await widget.repository.upsertDecoration(
                        deco.copyWith(scale: scale),
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(ctx.l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSortAndFilterSheet(BuildContext context) async {
    var tempFilter = _vm.filter;
    var tempSort = _vm.sortOption;
    final repo = widget.repository;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          builder: (ctx, scrollCtrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ctx.l10n.sortAndFilter,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempFilter = const LibraryFilter();
                          tempSort = BookSortOption.manual;
                        });
                      },
                      child: Text(ctx.l10n.clearAll),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Text(
                      ctx.l10n.sortBy,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final opt in BookSortOption.values)
                          ChoiceChip(
                            label: Text(opt.label),
                            selected: tempSort == opt,
                            onSelected: (_) =>
                                setModalState(() => tempSort = opt),
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      ctx.l10n.byShelf,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final s in repo.shelves)
                          FilterChip(
                            label: Text(s.name),
                            selected: tempFilter.shelfIds.contains(s.id),
                            onSelected: (sel) {
                              final next = {...tempFilter.shelfIds};
                              sel ? next.add(s.id) : next.remove(s.id);
                              setModalState(
                                () => tempFilter = tempFilter.copyWith(
                                  shelfIds: next,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      ctx.l10n.byFormat,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final f in BookFormat.values)
                          FilterChip(
                            label: Text(f.label),
                            selected: tempFilter.formats.contains(f.code),
                            onSelected: (sel) {
                              final next = {...tempFilter.formats};
                              sel ? next.add(f.code) : next.remove(f.code);
                              setModalState(
                                () => tempFilter = tempFilter.copyWith(
                                  formats: next,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    if (repo.allAuthors.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        ctx.l10n.byAuthors,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final a in repo.allAuthors)
                            FilterChip(
                              label: Text(a),
                              selected: tempFilter.authors.contains(a),
                              onSelected: (sel) {
                                final next = {...tempFilter.authors};
                                sel ? next.add(a) : next.remove(a);
                                setModalState(
                                  () => tempFilter = tempFilter.copyWith(
                                    authors: next,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      ctx.l10n.byGenres,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final g in repo.genresCatalog.take(16))
                          FilterChip(
                            label: Text(g),
                            selected: tempFilter.genres.contains(g),
                            onSelected: (sel) {
                              final next = {...tempFilter.genres};
                              sel ? next.add(g) : next.remove(g);
                              setModalState(
                                () => tempFilter = tempFilter.copyWith(
                                  genres: next,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      ctx.l10n.byDate,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final df in FilterDateField.values)
                          ChoiceChip(
                            label: Text(df.label),
                            selected: tempFilter.dateField == df,
                            onSelected: (_) => setModalState(
                              () => tempFilter = tempFilter.copyWith(
                                dateField: df,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ctx.l10n.onlyBooksWithoutPageCount),
                      value: tempFilter.onlyWithoutPageCount,
                      onChanged: (v) => setModalState(
                        () => tempFilter = tempFilter.copyWith(
                          onlyWithoutPageCount: v,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      _vm.setSortOption(tempSort);
                      _vm.setFilter(tempFilter);
                      Navigator.pop(ctx);
                    },
                    child: Text(ctx.l10n.apply),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openShelfAppearanceSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return ListenableBuilder(
          listenable: widget.repository,
          builder: (ctx, _) {
            final s = widget.repository.settings;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.78,
              builder: (ctx, scrollCtrl) => ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    ctx.l10n.shelvesAndDisplay,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ctx.l10n.displayMode,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in ShelfViewMode.values)
                        ChoiceChip(
                          label: Text(m.label),
                          selected: s.viewMode == m,
                          onSelected: (_) => widget.repository.updateSettings(
                            s.copyWith(viewMode: m),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ctx.l10n.layout,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final l in ShelfLayoutMode.values)
                        ChoiceChip(
                          label: Text(l.label),
                          selected: s.layoutMode == l,
                          onSelected: (_) => widget.repository.updateSettings(
                            s.copyWith(layoutMode: l),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ctx.l10n.bookHeight,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final h in BookHeightSize.values)
                        ChoiceChip(
                          label: Text(h.label),
                          selected: s.bookHeight == h,
                          onSelected: (_) => widget.repository.updateSettings(
                            s.copyWith(bookHeight: h),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ctx.l10n.spacing,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final sp in ShelfSpacing.values)
                        ChoiceChip(
                          label: Text(sp.label),
                          selected: s.shelfSpacing == sp,
                          onSelected: (_) => widget.repository.updateSettings(
                            s.copyWith(shelfSpacing: sp),
                          ),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                  ShelfStyleControls(
                    settings: s,
                    onChanged: widget.repository.updateSettings,
                  ),
                  const Divider(height: 24),
                  Text(
                    ctx.l10n.progressAndRatingIndicators,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.progressInReadingBooks),
                    value: s.showProgressReading,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressReading: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.progressInToReadBooks),
                    value: s.showProgressToRead,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressToRead: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.ratingInFinishedBooks),
                    value: s.showRatingFinished,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showRatingFinished: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.progressInAbandonedBooks),
                    value: s.showProgressAbandoned,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressAbandoned: v),
                    ),
                  ),
                  const Divider(height: 20),
                  Text(
                    ctx.l10n.visualElements,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.bookCountPerShelf),
                    value: s.showShelfBookCount,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showShelfBookCount: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.goalBadges),
                    value: s.showGoalBadges,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showGoalBadges: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.favoriteBadges),
                    value: s.showFavoriteBadges,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showFavoriteBadges: v),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(ctx.l10n.shelfColors),
                    value: s.showShelfColors,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showShelfColors: v),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Aviso superior del modo de edición de rincones.
class _CornerEditBanner extends StatelessWidget {
  const _CornerEditBanner({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.yard_outlined, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.cornerEditTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.cornerEditHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onDone,
            child: Text(context.l10n.cornerEditDone),
          ),
        ],
      ),
    );
  }
}

class _ShelfSection extends StatelessWidget {
  const _ShelfSection({
    required this.shelf,
    required this.books,
    required this.decorations,
    required this.settings,
    required this.vm,
    required this.goalBookIds,
    required this.onOpenShelf,
    required this.onShareShelf,
    required this.onCustomizeShelf,
    required this.onSortShelf,
    required this.editMode,
    required this.onEditCorners,
    required this.onAddDecorationAt,
    required this.onTapDecoration,
    required this.onRemoveDecoration,
    required this.onMoveDecoration,
  });

  final Shelf shelf;
  final List<Book> books;
  final List<ShelfDecoration> decorations;
  final AppSettings settings;
  final LibraryViewModel vm;
  final Set<String> goalBookIds;
  final VoidCallback onOpenShelf;
  final VoidCallback onShareShelf;
  final VoidCallback onCustomizeShelf;
  final VoidCallback onSortShelf;
  final bool editMode;
  final VoidCallback onEditCorners;
  final ValueChanged<double> onAddDecorationAt;
  final ValueChanged<ShelfDecoration> onTapDecoration;
  final ValueChanged<ShelfDecoration> onRemoveDecoration;
  final void Function(ShelfDecoration deco, double position) onMoveDecoration;

  @override
  Widget build(BuildContext context) {
    final accent = settings.showShelfColors
        ? Color(shelf.colorHex)
        : Theme.of(context).colorScheme.primary;
    final iconData =
        ReadlogCatalogs.shelfIcons[shelf.iconKey] ?? Icons.auto_stories_rounded;

    ShelfBookEntry bookEntry(Book book) {
      final tile = BookShelfItemTile(
        book: book,
        shelfSlug: shelf.slug,
        settings: settings,
        isSelected: vm.selectedBookIds.contains(book.id),
        selectionMode: vm.selectionMode,
        isInGoal: goalBookIds.contains(book.id),
        onTap: () => vm.selectionMode
            ? vm.toggleBookSelection(book.id)
            : context.push('/book/${book.id}'),
        onLongPress: () => vm.enterSelectionMode(book.id),
      );
      return ShelfBookEntry(id: book.id, width: tile.width, child: tile);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onOpenShelf,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(iconData, color: accent, size: 22),
                        const SizedBox(width: 8),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Text(
                            shelf.name,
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
                              '${books.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded),
                onSelected: (v) {
                  if (v == 'select') vm.enterSelectionMode();
                  if (v == 'share') onShareShelf();
                  if (v == 'sort') onSortShelf();
                  if (v == 'customize') onCustomizeShelf();
                  if (v == 'corners') onEditCorners();
                },
                itemBuilder: (menuContext) => [
                  PopupMenuItem(
                    value: 'select',
                    child: Text(menuContext.l10n.selectBooks),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Text(menuContext.l10n.shareShelf),
                  ),
                  PopupMenuItem(
                    value: 'sort',
                    child: Text(menuContext.l10n.sortBooks),
                  ),
                  PopupMenuItem(
                    value: 'customize',
                    child: Text(menuContext.l10n.customizeShelf),
                  ),
                  PopupMenuItem(
                    value: 'corners',
                    child: Text(menuContext.l10n.editCorners),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (books.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                context.l10n.emptyShelf(shelf.name),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else if (settings.layoutMode == ShelfLayoutMode.list)
            Column(
              children: [
                for (final book in books.take(5))
                  _BookListTile(
                    book: book,
                    shelfName: shelf.name,
                    isSelected: vm.selectedBookIds.contains(book.id),
                    selectionMode: vm.selectionMode,
                    onTap: () => vm.selectionMode
                        ? vm.toggleBookSelection(book.id)
                        : context.push('/book/${book.id}'),
                    onLongPress: () => vm.enterSelectionMode(book.id),
                  ),
              ],
            )
          else
            ShelfRows(
              boardColorHex: ReadlogCatalogs.resolveBoardColorHex(
                settings.shelfWoodStyle,
                shelf.shelfBoardColorHex,
              ),
              rowHeight: settings.bookHeight.height + 16,
              bookGap: settings.shelfSpacing.gap,
              lightingStyle: settings.shelfLighting,
              editMode: editMode,
              decorations: decorations,
              onTapDecoration: onTapDecoration,
              onRemoveDecoration: onRemoveDecoration,
              onAddDecorationAt: onAddDecorationAt,
              onMoveDecoration: onMoveDecoration,
              books: [for (final book in books) bookEntry(book)],
            ),
        ],
      ),
    );
  }
}

class _MergedSearchResultsView extends StatelessWidget {
  const _MergedSearchResultsView({
    required this.books,
    required this.shelves,
    required this.settings,
    required this.vm,
    required this.goalBookIds,
  });

  final List<Book> books;
  final List<Shelf> shelves;
  final AppSettings settings;
  final LibraryViewModel vm;
  final Set<String> goalBookIds;

  @override
  Widget build(BuildContext context) {
    final shelfById = {for (final s in shelves) s.id: s};
    if (books.isEmpty) {
      return Center(child: Text(context.l10n.noMatchingBooks));
    }
    if (settings.layoutMode == ShelfLayoutMode.list) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: books.length,
        itemBuilder: (context, i) {
          final b = books[i];
          return _BookListTile(
            book: b,
            shelfName: shelfById[b.shelfId]?.name ?? '',
            isSelected: vm.selectedBookIds.contains(b.id),
            selectionMode: vm.selectionMode,
            onTap: () => vm.selectionMode
                ? vm.toggleBookSelection(b.id)
                : context.push('/book/${b.id}'),
            onLongPress: () => vm.enterSelectionMode(b.id),
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 128,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.64,
        ),
        itemCount: books.length,
        itemBuilder: (context, i) {
          final b = books[i];
          final shelf = shelfById[b.shelfId];
          return BookShelfItemTile(
            book: b,
            shelfSlug: shelf?.slug ?? ShelfSlug.custom,
            settings: settings,
            isSelected: vm.selectedBookIds.contains(b.id),
            selectionMode: vm.selectionMode,
            isInGoal: goalBookIds.contains(b.id),
            onTap: () => vm.selectionMode
                ? vm.toggleBookSelection(b.id)
                : context.push('/book/${b.id}'),
            onLongPress: () => vm.enterSelectionMode(b.id),
          );
        },
      ),
    );
  }
}

class _BookListTile extends StatelessWidget {
  const _BookListTile({
    required this.book,
    required this.shelfName,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  final Book book;
  final String shelfName;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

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

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState({required this.onAddBook});

  final VoidCallback onAddBook;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shelves,
              size: 72,
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.libraryReady,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.libraryEmptyDescription,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAddBook,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.addFirstBook),
            ),
          ],
        ),
      ),
    );
  }
}
