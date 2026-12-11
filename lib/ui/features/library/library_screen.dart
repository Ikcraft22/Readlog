import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../core/widgets/book_cover_widget.dart';
import 'library_view_model.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final LibraryViewModel _vm;
  bool _searching = false;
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
            _searching || !_vm.filter.isEmpty || _vm.searchQuery.isNotEmpty;
        final allFiltered = _vm.filterAndSortBooks(repo.books);

        return Scaffold(
          appBar: AppBar(
            title: _searching
                ? TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Buscar por título, autor o ISBN...',
                      border: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: _vm.setSearchQuery,
                  )
                : const Text('Biblioteca'),
            actions: [
              if (_vm.selectionMode) ...[
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${_vm.selectedBookIds.length} seleccionados',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Seleccionar todos',
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => _vm.selectAllVisible(allFiltered),
                ),
                IconButton(
                  tooltip: 'Cancelar selección',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _vm.exitSelectionMode,
                ),
              ] else ...[
                IconButton(
                  tooltip: _searching
                      ? 'Cerrar búsqueda'
                      : 'Buscar en tus libros',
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
                  tooltip: 'Ordenar y filtrar',
                  icon: Badge(
                    isLabelVisible: !_vm.filter.isEmpty,
                    child: const Icon(Icons.tune_rounded),
                  ),
                  onPressed: () => _openSortAndFilterSheet(context),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Más opciones',
                  onSelected: (value) {
                    if (value == 'select') {
                      _vm.enterSelectionMode();
                    } else if (value == 'appearance') {
                      _openShelfAppearanceSheet(context);
                    } else if (value == 'new_shelf') {
                      _createCustomShelf(context);
                    } else if (value == 'series') {
                      context.push('/library/series');
                    } else if (value == 'quotes') {
                      context.push('/library/quotes');
                    } else if (value == 'purchases') {
                      context.push('/library/purchases');
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'select',
                      child: ListTile(
                        leading: Icon(Icons.checklist_rounded),
                        title: Text('Seleccionar libros'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'appearance',
                      child: ListTile(
                        leading: Icon(Icons.view_quilt_rounded),
                        title: Text('Estantes y visualización'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'new_shelf',
                      child: ListTile(
                        leading: Icon(Icons.create_new_folder_outlined),
                        title: Text('Nuevo estante'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'series',
                      child: ListTile(
                        leading: Icon(Icons.collections_bookmark_outlined),
                        title: Text('Series'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'quotes',
                      child: ListTile(
                        leading: Icon(Icons.format_quote_rounded),
                        title: Text('Citas y notas'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'purchases',
                      child: ListTile(
                        leading: Icon(Icons.receipt_long_outlined),
                        title: Text('Registros de compra'),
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
                      label: const Text('Series'),
                      onPressed: () => context.push('/library/series'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.format_quote_rounded, size: 17),
                      label: Text('Citas y notas (${repo.quotes.length})'),
                      onPressed: () => context.push('/library/quotes'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.receipt_long_outlined, size: 17),
                      label: Text('Compras (${repo.purchases.length})'),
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
              Expanded(
                child: repo.books.isEmpty
                    ? _EmptyLibraryState(
                        onAddBook: () => context.push('/add-book'),
                      )
                    : showAllMerged
                    ? _MergedSearchResultsView(
                        books: allFiltered,
                        shelves: repo.shelves,
                        settings: settings,
                        vm: _vm,
                        goalBookIds: goalBookIds,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: shelves.length,
                        itemBuilder: (context, idx) {
                          final shelf = shelves[idx];
                          final shelfSort = shelf.preferredSortCode != null
                              ? BookSortOption.fromCode(shelf.preferredSortCode)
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
                            onOpenShelf: () =>
                                context.push('/library/shelf/${shelf.id}'),
                            onShareShelf: () => _shareShelf(shelf, shelfBooks),
                            onCustomizeShelf: () =>
                                _openCustomizeShelfDialog(context, shelf),
                            onSortShelf: () =>
                                _openShelfSortDialog(context, shelf),
                            onAddDecoration: () =>
                                _openAddDecorationSheet(context, shelf),
                            onTapDecoration: (deco) =>
                                _openEditDecorationSheet(context, deco),
                          );
                        },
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
                label: const Text('Mover estante'),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickShelfForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Formato'),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickFormatForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.language_rounded),
                label: const Text('Idioma'),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickLanguageForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.category_outlined),
                label: const Text('Añadir género'),
                onPressed: ids.isEmpty
                    ? null
                    : () => _pickGenreForBatch(context, ids),
              ),
              TextButton.icon(
                icon: const Icon(Icons.label_outline_rounded),
                label: const Text('Añadir etiqueta'),
                onPressed: ids.isEmpty
                    ? null
                    : () => _addTagForBatch(context, ids),
              ),
              if (_vm.canStackSelected())
                TextButton.icon(
                  icon: const Icon(Icons.layers_rounded),
                  label: const Text('Apilar'),
                  onPressed: _vm.stackSelectedBooks,
                ),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                label: const Text(
                  'Eliminar',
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
          const ListTile(title: Text('Mover libros seleccionados a...')),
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
          const ListTile(title: Text('Cambiar formato')),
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
          const ListTile(title: Text('Asignar idioma')),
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
        title: const Text('Añadir género'),
        content: SizedBox(
          width: 340,
          height: 320,
          child: Column(
            children: [
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  labelText: 'Nuevo género (opcional)',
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
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Añadir'),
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
        title: const Text('Añadir etiqueta'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre de etiqueta'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (tag != null && tag.isNotEmpty) {
      await widget.repository.batchUpdateBooks(
        ids,
        (b) => b.copyWith(tags: {...b.tags, tag}.toList()),
      );
      _vm.exitSelectionMode();
    }
  }

  Future<void> _shareShelf(Shelf shelf, List<Book> books) async {
    final lines = [
      'Estante "${shelf.name}" en Readlog (${books.length} libros):',
      for (final b in books) '• ${b.title} — ${b.primaryAuthor}',
    ];
    await SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  Future<void> _createCustomShelf(BuildContext context) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo estante'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre del estante'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Crear'),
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
                    'Ordenar "${shelf.name}"',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () =>
                        setModalState(() => selected = BookSortOption.manual),
                    child: const Text('Restablecer a Manual'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final opt in BookSortOption.values)
                    RadioListTile<BookSortOption>(
                      value: opt,
                      groupValue: selected,
                      title: Text(opt.label),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selected = v);
                      },
                    ),
                ],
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
                  child: const Text('Aplicar orden'),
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
                  'Personalizar "${shelf.name}"',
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
                        boardColorHex: boardColorHex,
                        decorations: const [],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Elegir icono',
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
                const Text(
                  'Elegir color',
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
                const Text(
                  'Elegir color de la balda',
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
                      child: const Text('Restablecer'),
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
                      child: const Text('Guardar personalización'),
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
              'Rincones de Libro · ${shelf.name}',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text(
              'Añade objetos decorativos en la balda de tu estante (todos desbloqueados).',
            ),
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
                      avatar: Icon(
                        item.icon,
                        size: 18,
                        color: Color(item.colorHex),
                      ),
                      label: Text(item.label),
                      onPressed: () async {
                        await widget.repository.upsertDecoration(
                          ShelfDecoration(
                            id: const Uuid().v4(),
                            shelfId: shelf.id,
                            category: cat.key,
                            itemKey: item.key,
                            positionFraction: 0.72,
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
    var pos = deco.positionFraction;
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
                'Editar decoración',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const Text('Posición horizontal en la balda'),
              Slider(
                value: pos,
                min: 0.05,
                max: 0.9,
                onChanged: (v) => setModalState(() => pos = v),
              ),
              const Text('Tamaño'),
              Slider(
                value: scale,
                min: 0.7,
                max: 1.5,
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
                    label: const Text(
                      'Quitar',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      await widget.repository.upsertDecoration(
                        deco.copyWith(positionFraction: pos, scale: scale),
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Guardar'),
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
                      'Ordenar y filtrar',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempFilter = const LibraryFilter();
                          tempSort = BookSortOption.manual;
                        });
                      },
                      child: const Text('Borrar todo'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    const Text(
                      'Ordenar por',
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
                    const Text(
                      'Por estante',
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
                    const Text(
                      'Por formato',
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
                      const Text(
                        'Por autores',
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
                    const Text(
                      'Por géneros',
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
                    const Text(
                      'Por fecha',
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
                      title: const Text(
                        'Mostrar solo libros sin números de página',
                      ),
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
                    child: const Text('Aplicar'),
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
                    'Estantes y visualización',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Modo de visualización',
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
                  const Text(
                    'Disposición',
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
                  const Text(
                    'Altura del libro',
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
                  const Text(
                    'Espaciado',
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
                  const Text(
                    'Indicadores de progreso y calificación',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    title: const Text('Progreso en libros Leyendo'),
                    value: s.showProgressReading,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressReading: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Progreso en libros Por Leer'),
                    value: s.showProgressToRead,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressToRead: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Calificación en libros Terminados'),
                    value: s.showRatingFinished,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showRatingFinished: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Progreso en libros Abandonados'),
                    value: s.showProgressAbandoned,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showProgressAbandoned: v),
                    ),
                  ),
                  const Divider(height: 20),
                  const Text(
                    'Elementos visuales',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    title: const Text('Conteo de libros por estante'),
                    value: s.showShelfBookCount,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showShelfBookCount: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Insignias de objetivo'),
                    value: s.showGoalBadges,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showGoalBadges: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Insignias de favoritos'),
                    value: s.showFavoriteBadges,
                    onChanged: (v) => widget.repository.updateSettings(
                      s.copyWith(showFavoriteBadges: v),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Colores de estantes'),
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
    required this.onAddDecoration,
    required this.onTapDecoration,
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
  final VoidCallback onAddDecoration;
  final ValueChanged<ShelfDecoration> onTapDecoration;

  @override
  Widget build(BuildContext context) {
    final accent = settings.showShelfColors
        ? Color(shelf.colorHex)
        : Theme.of(context).colorScheme.primary;
    final iconData =
        ReadlogCatalogs.shelfIcons[shelf.iconKey] ?? Icons.auto_stories_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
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
                      Text(
                        shelf.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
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
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded),
                onSelected: (v) {
                  if (v == 'select') vm.enterSelectionMode();
                  if (v == 'share') onShareShelf();
                  if (v == 'sort') onSortShelf();
                  if (v == 'customize') onCustomizeShelf();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'select',
                    child: Text('Seleccionar libros'),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Text('Compartir estante'),
                  ),
                  PopupMenuItem(value: 'sort', child: Text('Ordenar libros')),
                  PopupMenuItem(
                    value: 'customize',
                    child: Text('Personalizar estante'),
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
                'Aún no hay libros en "${shelf.name}".',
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
            Column(
              children: [
                SizedBox(
                  height: settings.bookHeight.height + 12,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: books.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(width: settings.shelfSpacing.gap),
                    itemBuilder: (context, i) {
                      final book = books[i];
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: BookShelfItemTile(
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
                        ),
                      );
                    },
                  ),
                ),
                ShelfLedgeBar(
                  boardColorHex: shelf.shelfBoardColorHex,
                  decorations: decorations,
                  onAddDecoration: onAddDecoration,
                  onTapDecoration: onTapDecoration,
                ),
              ],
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
      return const Center(
        child: Text('No hay libros que coincidan con tu búsqueda o filtros.'),
      );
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
        leading: BookCoverThumbnail(book: book, width: 44, height: 66),
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            book.primaryAuthor,
            shelfName,
            if (book.genres.isNotEmpty) book.genres.first,
            if (book.pageCount != null) '${book.pageCount} pág.',
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
              'Tu biblioteca está lista',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Escanea un ISBN, busca en línea o añade tu primer libro manualmente para organizar tus estantes y registrar lecturas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAddBook,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar primer libro'),
            ),
          ],
        ),
      ),
    );
  }
}
