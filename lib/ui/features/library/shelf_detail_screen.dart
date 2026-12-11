import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../core/widgets/book_cover_widget.dart';
import 'library_view_model.dart';

class ShelfDetailScreen extends StatefulWidget {
  const ShelfDetailScreen({
    super.key,
    required this.repository,
    required this.shelfId,
  });

  final ReadlogRepository repository;
  final String shelfId;

  @override
  State<ShelfDetailScreen> createState() => _ShelfDetailScreenState();
}

class _ShelfDetailScreenState extends State<ShelfDetailScreen> {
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
        final shelf = repo.shelfById(widget.shelfId);
        if (shelf == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Estante')),
            body: const Center(child: Text('Estante no encontrado.')),
          );
        }

        final sortOpt = shelf.preferredSortCode != null
            ? BookSortOption.fromCode(shelf.preferredSortCode)
            : _vm.sortOption;
        final books = _vm.filterAndSortBooks(
          repo.booksForShelf(shelf.id),
          overrideSort: sortOpt,
        );
        final settings = repo.settings;
        final goalBookIds = repo.goals.expand((g) => g.selectedBookIds).toSet();

        return Scaffold(
          appBar: AppBar(
            title: _searching
                ? TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Filtrar en este estante...',
                      border: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: _vm.setSearchQuery,
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ReadlogCatalogs.shelfIcons[shelf.iconKey] ??
                            Icons.auto_stories,
                        color: Color(shelf.colorHex),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('${shelf.name} (${books.length})'),
                    ],
                  ),
            actions: [
              if (_vm.selectionMode) ...[
                IconButton(
                  tooltip: 'Seleccionar todos',
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => _vm.selectAllVisible(books),
                ),
                if (_vm.canStackSelected())
                  IconButton(
                    tooltip: 'Apilar libros',
                    icon: const Icon(Icons.layers_rounded),
                    onPressed: _vm.stackSelectedBooks,
                  ),
                IconButton(
                  tooltip: 'Salir de selección',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _vm.exitSelectionMode,
                ),
              ] else ...[
                IconButton(
                  icon: Icon(_searching ? Icons.close : Icons.search),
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
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'select') _vm.enterSelectionMode();
                    if (v == 'share') {
                      final text = [
                        'Estante "${shelf.name}" (${books.length}):',
                        for (final b in books)
                          '• ${b.title} — ${b.primaryAuthor}',
                      ].join('\n');
                      await SharePlus.instance.share(ShareParams(text: text));
                    }
                    if (v == 'sort' && context.mounted) {
                      _openSortSheet(context, shelf);
                    }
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
                  ],
                ),
              ],
            ],
          ),
          body: books.isEmpty
              ? Center(child: Text('No hay libros en "${shelf.name}".'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 128,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.64,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, i) {
                    final b = books[i];
                    return BookShelfItemTile(
                      book: b,
                      shelfSlug: shelf.slug,
                      settings: settings,
                      isSelected: _vm.selectedBookIds.contains(b.id),
                      selectionMode: _vm.selectionMode,
                      isInGoal: goalBookIds.contains(b.id),
                      onTap: () => _vm.selectionMode
                          ? _vm.toggleBookSelection(b.id)
                          : context.push('/book/${b.id}'),
                      onLongPress: () => _vm.enterSelectionMode(b.id),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _openSortSheet(BuildContext context, shelf) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView(
        children: [
          ListTile(
            title: Text(
              'Ordenar "${shelf.name}"',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            trailing: TextButton(
              onPressed: () async {
                await widget.repository.upsertShelf(
                  shelf.copyWith(preferredSortCode: BookSortOption.manual.code),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Manual'),
            ),
          ),
          for (final opt in BookSortOption.values)
            ListTile(
              title: Text(opt.label),
              trailing: shelf.preferredSortCode == opt.code
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () async {
                await widget.repository.upsertShelf(
                  shelf.copyWith(preferredSortCode: opt.code),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }
}
