import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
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
            appBar: AppBar(title: Text(context.l10n.shelf)),
            body: Center(child: Text(context.l10n.shelfNotFound)),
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
                    decoration: InputDecoration(
                      hintText: context.l10n.filterInShelf,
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
                  tooltip: context.l10n.selectAll,
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => _vm.selectAllVisible(books),
                ),
                if (_vm.canStackSelected())
                  IconButton(
                    tooltip: context.l10n.stackBooks,
                    icon: const Icon(Icons.layers_rounded),
                    onPressed: _vm.stackSelectedBooks,
                  ),
                IconButton(
                  tooltip: context.l10n.exitSelection,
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
                        context.l10n.shelfShareTitle(shelf.name, books.length),
                        for (final b in books)
                          context.l10n.shareShelfBookLine(
                            b.title,
                            b.primaryAuthor,
                          ),
                      ].join('\n');
                      await SharePlus.instance.share(ShareParams(text: text));
                    }
                    if (v == 'sort' && context.mounted) {
                      _openSortSheet(context, shelf);
                    }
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
                  ],
                ),
              ],
            ],
          ),
          body: _vm.searchError != null
              ? Center(
                  child: Text(
                    context.l10n.searchIndexError(_vm.searchError!),
                    textAlign: TextAlign.center,
                  ),
                )
              : _vm.isSearchLoading
              ? const Center(child: CircularProgressIndicator())
              : books.isEmpty
              ? Center(child: Text(context.l10n.noBooksInShelf(shelf.name)))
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
              ctx.l10n.sortShelfTitle(shelf.name),
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            trailing: TextButton(
              onPressed: () async {
                await widget.repository.upsertShelf(
                  shelf.copyWith(preferredSortCode: BookSortOption.manual.code),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(ctx.l10n.manualSort),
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
