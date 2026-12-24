import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../../domain/use_cases/color_group.dart';
import '../../../data/services/cover_storage_service.dart';
import '../../../data/repositories/readlog_repository.dart'
    show ReadlogRepository;

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({required ReadlogRepository repository})
    : _repo = repository {
    _repo.addListener(_onRepoChanged);
  }

  final ReadlogRepository _repo;
  static const _uuid = Uuid();

  String _searchQuery = '';
  Set<String> _matchingBookIds = {};
  int _searchGeneration = 0;
  bool _searchResultsReady = true;
  String? _searchError;
  BookSortOption _sortOption = BookSortOption.manual;
  LibraryFilter _filter = const LibraryFilter();
  final Set<ColorGroup> _colorGroups = {};
  bool _selectionMode = false;
  final Set<String> _selectedBookIds = {};

  String get searchQuery => _searchQuery;
  bool get isSearchLoading =>
      _searchQuery.trim().isNotEmpty && !_searchResultsReady;
  String? get searchError => _searchError;
  BookSortOption get sortOption => _sortOption;
  LibraryFilter get filter => _filter;
  bool get selectionMode => _selectionMode;
  Set<ColorGroup> get colorGroups => Set.unmodifiable(_colorGroups);

  ColorGroup _colorGroup(Book book) => colorGroupOf(
    book.spineColorHex ??
        CoverStorageService.deterministicSpineColor(book.title),
  );

  /// Familias presentes en la biblioteca, más las que sigan elegidas.
  List<ColorGroup> get availableColorGroups {
    final present = {..._repo.books.map(_colorGroup), ..._colorGroups};
    return ColorGroup.values.where(present.contains).toList();
  }

  void toggleColorGroup(ColorGroup group) {
    if (!_colorGroups.remove(group)) _colorGroups.add(group);
    notifyListeners();
  }
  Set<String> get selectedBookIds => Set.unmodifiable(_selectedBookIds);

  void _onRepoChanged() {
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      notifyListeners();
    } else {
      _startSearch(query);
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchGeneration++;
      _matchingBookIds = {};
      _searchResultsReady = true;
      _searchError = null;
      notifyListeners();
      return;
    }
    _startSearch(trimmed);
  }

  void _startSearch(String query) {
    final generation = ++_searchGeneration;
    _matchingBookIds = {};
    _searchResultsReady = false;
    _searchError = null;
    notifyListeners();
    unawaited(_loadSearchResults(query, generation));
  }

  Future<void> _loadSearchResults(String query, int generation) async {
    try {
      final result = await _repo.searchBookIds(query);
      if (generation != _searchGeneration) return;
      _matchingBookIds = result;
      _searchResultsReady = true;
    } on SqliteException catch (error) {
      if (generation != _searchGeneration) return;
      _searchError = error.toString();
      _searchResultsReady = true;
    }
    notifyListeners();
  }

  void setSortOption(BookSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setFilter(LibraryFilter next) {
    _filter = next;
    notifyListeners();
  }

  void clearFilter() {
    _filter = const LibraryFilter();
    _colorGroups.clear();
    notifyListeners();
  }

  void enterSelectionMode([String? initialBookId]) {
    _selectionMode = true;
    if (initialBookId != null) {
      _selectedBookIds.add(initialBookId);
    }
    notifyListeners();
  }

  void exitSelectionMode() {
    _selectionMode = false;
    _selectedBookIds.clear();
    notifyListeners();
  }

  void toggleBookSelection(String bookId) {
    if (!_selectionMode) _selectionMode = true;
    if (_selectedBookIds.contains(bookId)) {
      _selectedBookIds.remove(bookId);
      if (_selectedBookIds.isEmpty) _selectionMode = false;
    } else {
      _selectedBookIds.add(bookId);
    }
    notifyListeners();
  }

  void selectAllVisible(List<Book> visibleBooks) {
    _selectionMode = true;
    _selectedBookIds
      ..clear()
      ..addAll(visibleBooks.map((b) => b.id));
    notifyListeners();
  }

  List<Shelf> visibleShelves() {
    return _repo.shelves.where((s) {
      if (s.isHidden) return false;
      if (!s.isVisibleWhenEmpty && _repo.booksForShelf(s.id).isEmpty) {
        return false;
      }
      return true;
    }).toList();
  }

  List<Book> filterAndSortBooks(
    List<Book> source, {
    BookSortOption? overrideSort,
  }) {
    final isSearching = _searchQuery.trim().isNotEmpty;
    final filtered = source.where((b) {
      if (isSearching &&
          (!_searchResultsReady || !_matchingBookIds.contains(b.id))) {
        return false;
      }

      if (_colorGroups.isNotEmpty && !_colorGroups.contains(_colorGroup(b))) {
        return false;
      }
      if (_filter.shelfIds.isNotEmpty &&
          !_filter.shelfIds.contains(b.shelfId)) {
        return false;
      }
      if (_filter.genres.isNotEmpty &&
          !b.genres.any((g) => _filter.genres.contains(g))) {
        return false;
      }
      if (_filter.authors.isNotEmpty &&
          !b.authors.any((a) => _filter.authors.contains(a))) {
        return false;
      }
      if (_filter.formats.isNotEmpty &&
          !_filter.formats.contains(b.format.code)) {
        return false;
      }
      if (_filter.tags.isNotEmpty &&
          !b.tags.any((t) => _filter.tags.contains(t))) {
        return false;
      }
      if (_filter.onlyWithoutPageCount &&
          b.pageCount != null &&
          b.pageCount! > 0) {
        return false;
      }
      if (_filter.dateField != FilterDateField.none) {
        final target = switch (_filter.dateField) {
          FilterDateField.added => b.createdAt,
          FilterDateField.started => b.startedAt,
          FilterDateField.finished => b.finishedAt,
          FilterDateField.none => null,
        };
        if (target == null) return false;
        if (_filter.dateFrom != null && target.isBefore(_filter.dateFrom!)) {
          return false;
        }
        if (_filter.dateTo != null && target.isAfter(_filter.dateTo!)) {
          return false;
        }
      }
      return true;
    }).toList();

    final effectiveSort = overrideSort ?? _sortOption;
    filtered.sort((a, b) {
      return switch (effectiveSort) {
        BookSortOption.manual => a.manualOrder.compareTo(b.manualOrder),
        BookSortOption.title => a.title.toLowerCase().compareTo(
          b.title.toLowerCase(),
        ),
        BookSortOption.authorLast => _lastName(
          a.primaryAuthor,
        ).compareTo(_lastName(b.primaryAuthor)),
        BookSortOption.authorFirst => a.primaryAuthor.toLowerCase().compareTo(
          b.primaryAuthor.toLowerCase(),
        ),
        BookSortOption.dateAdded => b.createdAt.compareTo(a.createdAt),
        BookSortOption.dateStarted => (b.startedAt ?? DateTime(1900)).compareTo(
          a.startedAt ?? DateTime(1900),
        ),
        BookSortOption.dateFinished =>
          (b.finishedAt ?? DateTime(1900)).compareTo(
            a.finishedAt ?? DateTime(1900),
          ),
        BookSortOption.lastRead => (b.lastReadAt ?? DateTime(1900)).compareTo(
          a.lastReadAt ?? DateTime(1900),
        ),
        BookSortOption.rating => (b.rating ?? -1).compareTo(a.rating ?? -1),
        BookSortOption.publishedDate => (b.publishedDate ?? '').compareTo(
          a.publishedDate ?? '',
        ),
        BookSortOption.tags =>
          (a.tags.isEmpty ? 'zzz' : a.tags.first).compareTo(
            b.tags.isEmpty ? 'zzz' : b.tags.first,
          ),
        BookSortOption.pages => (b.pageCount ?? 0).compareTo(a.pageCount ?? 0),
        BookSortOption.genres =>
          (a.genres.isEmpty ? 'zzz' : a.genres.first).compareTo(
            b.genres.isEmpty ? 'zzz' : b.genres.first,
          ),
      };
    });
    return filtered;
  }

  String _lastName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return (parts.isEmpty ? fullName : parts.last).toLowerCase();
  }

  bool canStackSelected() {
    if (_selectedBookIds.length < 2) return false;
    final selectedBooks = _repo.books
        .where((b) => _selectedBookIds.contains(b.id))
        .toList();
    if (selectedBooks.length < 2) return false;
    final shelfId = selectedBooks.first.shelfId;
    return selectedBooks.every((b) => b.shelfId == shelfId);
  }

  Future<void> stackSelectedBooks() async {
    if (!canStackSelected()) return;
    final stackId = _uuid.v4();
    await _repo.batchUpdateBooks(
      _selectedBookIds.toList(),
      (b) => b.copyWith(stackGroupId: stackId),
    );
    exitSelectionMode();
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }
}
