import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/background_catalog.dart';
import 'data/repositories/readlog_repository.dart';
import 'data/services/book_source_search_service.dart';
import 'data/services/book_search_service.dart';
import 'data/services/ebook_import_service.dart';
import 'data/services/ebook_service.dart';
import 'data/services/gutenberg_service.dart';
import 'data/services/home_widget_service.dart';
import 'ui/core/theme/readlog_theme.dart';
import 'ui/core/widgets/background_image_layer.dart';
import 'ui/core/widgets/responsive_scaffold.dart';
import 'ui/features/add_book/add_book_screens.dart';
import 'ui/features/add_book/source_search_screen.dart';
import 'ui/features/book_detail/book_detail_screen.dart';
import 'ui/features/library/library_collections_screens.dart';
import 'ui/features/library/library_screen.dart';
import 'ui/features/library/library_tidy_screen.dart';
import 'ui/features/library/shelf_detail_screen.dart';
import 'ui/features/profile/goals_screen.dart';
import 'ui/features/profile/profile_screen.dart';
import 'ui/features/reader/ebook_reader_screen.dart';
import 'ui/features/reader/pdf_reader_screen.dart';
import 'ui/features/settings/settings_routes.dart';
import 'ui/features/stats/stats_screen.dart';
import 'l10n/generated/app_localizations.dart';

class ReadlogApp extends StatefulWidget {
  ReadlogApp({super.key, required this.repository})
    : _router = _createRouter(repository);

  final ReadlogRepository repository;
  final GoRouter _router;

  @override
  State<ReadlogApp> createState() => _ReadlogAppState();

  static GoRouter _createRouter(ReadlogRepository repository) {
    final searchService = BookSearchService();

    return GoRouter(
      initialLocation: '/library',
      overridePlatformDefaultLocation: true,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ResponsiveShellScaffold(
              navigationShell: navigationShell,
              repository: repository,
              onOpenAddBook: () => showAddBookOptionsSheet(context, repository),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/library',
                  builder: (_, __) => LibraryScreen(repository: repository),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/stats',
                  builder: (_, __) => StatsScreen(repository: repository),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/explore',
                  builder: (_, __) => ExploreRecommendationsScreen(
                    repository: repository,
                    searchService: searchService,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (_, __) => ProfileScreen(repository: repository),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/add-book/scanner',
          builder: (_, __) => BarcodeScannerScreen(
            repository: repository,
            searchService: searchService,
          ),
        ),
        GoRoute(
          path: '/add-book/online',
          builder: (_, __) => OnlineBookSearchScreen(
            repository: repository,
            searchService: searchService,
          ),
        ),
        GoRoute(
          path: '/add-book/manual',
          builder: (_, __) => ManualBookFormScreen(repository: repository),
        ),
        GoRoute(
          path: '/add-book/gutenberg',
          builder: (context, state) => SourceSearchScreen(
            repository: repository,
            searchService: BookSourceSearchService(),
            importer: EbookImportService(
              gutenberg: GutenbergService(),
              ebooks: EbookService(),
              repository: repository,
            ),
            attachBookId: state.uri.queryParameters['attach'],
          ),
        ),
        GoRoute(
          path: '/shelf/:shelfId',
          builder: (context, state) => ShelfDetailScreen(
            repository: repository,
            shelfId: state.pathParameters['shelfId']!,
          ),
        ),
        GoRoute(
          path: '/book/:bookId/read',
          builder: (context, state) => EbookReaderScreen(
            repository: repository,
            bookId: state.pathParameters['bookId']!,
            initialChapterIndex: int.tryParse(
              state.uri.queryParameters['chapter'] ?? '',
            ),
            initialScrollFraction: double.tryParse(
              state.uri.queryParameters['scroll'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: '/book/:bookId/read-pdf',
          builder: (context, state) => PdfReaderScreen(
            repository: repository,
            bookId: state.pathParameters['bookId']!,
          ),
        ),
        GoRoute(
          path: '/book/:bookId',
          builder: (context, state) => BookDetailScreen(
            key: ValueKey(state.uri.toString()),
            repository: repository,
            bookId: state.pathParameters['bookId']!,
            autoStartTimer: state.uri.queryParameters['timer'] == '1',
          ),
        ),
        GoRoute(
          path: '/library/series',
          builder: (_, __) => SeriesListScreen(repository: repository),
        ),
        GoRoute(
          path: '/library/tidy',
          builder: (_, __) => LibraryTidyScreen(repository: repository),
        ),
        GoRoute(
          path: '/library/quotes',
          builder: (_, __) => QuotesAndNotesScreen(repository: repository),
        ),
        GoRoute(
          path: '/library/purchases',
          builder: (_, __) => PurchaseRecordsScreen(repository: repository),
        ),
        GoRoute(
          path: '/profile/goals',
          builder: (_, __) => GoalsScreen(repository: repository),
        ),
        ...settingsRoutes(repository: repository),
      ],
    );
  }
}

class _ReadlogAppState extends State<ReadlogApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HomeWidgetService.listenForRoutes(_openFromWidget);
  }

  void _openFromWidget(String route) {
    if (!mounted) return;
    if (route == '/library' || route == '/stats') {
      widget._router.go(route);
    } else {
      widget._router.push(route);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        widget.repository.driveAccount != null) {
      widget.repository.syncWithDrive();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget._router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Readlog',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ReadlogTheme.buildTheme(widget.repository.settings),
          builder: (context, child) => Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _ReadlogBackgroundPainter(
                  pattern: widget.repository.settings.backgroundPattern,
                  background: ReadlogTheme.backgroundColorFor(
                    widget.repository.settings,
                  ),
                  foreground: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (BackgroundCatalog.usesImageLayer(
                widget.repository.settings.backgroundPattern,
              ))
                BackgroundImageLayer(
                  pattern: widget.repository.settings.backgroundPattern,
                  photoPath: widget.repository.settings.backgroundPhotoPath,
                  background: ReadlogTheme.backgroundColorFor(
                    widget.repository.settings,
                  ),
                ),
              child ?? const SizedBox.shrink(),
            ],
          ),
          routerConfig: widget._router,
        );
      },
    );
  }
}

class _ReadlogBackgroundPainter extends CustomPainter {
  const _ReadlogBackgroundPainter({
    required this.pattern,
    required this.background,
    required this.foreground,
  });

  final String pattern;
  final Color background;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(background, BlendMode.src);
    final patternPaint = Paint()
      ..color = foreground.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    if (pattern == 'dots') {
      for (var y = 12.0; y < size.height; y += 24) {
        for (var x = 12.0; x < size.width; x += 24) {
          canvas.drawCircle(Offset(x, y), 1.2, patternPaint);
        }
      }
    } else if (pattern == 'lines' || pattern == 'paper') {
      for (var y = 24.0; y < size.height; y += 24) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), patternPaint);
      }
      if (pattern == 'paper') {
        patternPaint.color = foreground.withValues(alpha: 0.035);
        for (var x = 32.0; x < size.width; x += 32) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), patternPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ReadlogBackgroundPainter oldDelegate) =>
      pattern != oldDelegate.pattern ||
      background != oldDelegate.background ||
      foreground != oldDelegate.foreground;
}
