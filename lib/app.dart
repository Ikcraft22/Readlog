import 'package:go_router/go_router.dart';

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path/path.dart' as p;

import 'data/repositories/readlog_repository.dart';
import 'data/services/book_search_service.dart';
import 'data/services/google_drive_sync_service.dart';
import 'data/services/import_export_service.dart';
import 'data/services/kobo_import_service_platform.dart';
import 'l10n/context_localizations.dart';
import 'ui/core/theme/readlog_theme.dart';
import 'ui/core/widgets/responsive_scaffold.dart';
import 'ui/features/add_book/add_book_screens.dart';
import 'ui/features/book_detail/book_detail_screen.dart';
import 'ui/features/library/library_collections_screens.dart';
import 'ui/features/library/library_screen.dart';
import 'ui/features/library/shelf_detail_screen.dart';
import 'ui/features/profile/goals_screen.dart';
import 'ui/features/profile/profile_screen.dart';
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
          path: '/shelf/:shelfId',
          builder: (context, state) => ShelfDetailScreen(
            repository: repository,
            shelfId: state.pathParameters['shelfId']!,
          ),
        ),
        GoRoute(
          path: '/book/:bookId',
          builder: (context, state) => BookDetailScreen(
            repository: repository,
            bookId: state.pathParameters['bookId']!,
          ),
        ),
        GoRoute(
          path: '/library/series',
          builder: (_, __) => SeriesListScreen(repository: repository),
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
        GoRoute(
          path: '/settings',
          builder: (_, __) => SettingsScreen(repository: repository),
        ),
      ],
    );
  }
}

class _ReadlogAppState extends State<ReadlogApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
          routerConfig: widget._router,
        );
      },
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  Future<void> _connectDrive(BuildContext context) async {
    if (kIsWeb) {
      _showImportError(context, context.l10n.driveAvailablePlatforms);
      return;
    }

    if (Platform.isAndroid || Platform.isIOS) {
      try {
        await repository.connectGoogleDrive();
      } catch (error) {
        if (context.mounted) {
          _showImportError(context, context.l10n.driveConnectError('$error'));
        }
      }
      return;
    }
    if (!Platform.isWindows) {
      _showImportError(context, context.l10n.driveUnsupportedPlatform);
      return;
    }

    var clientId = await repository.driveService.getSavedDesktopClientId();
    if (clientId == null || clientId.trim().isEmpty) {
      if (!context.mounted) return;
      clientId = await _configureDesktopOAuth(context);
    }
    if (clientId == null || clientId.trim().isEmpty || !context.mounted) return;
    try {
      await repository.connectGoogleDrive(desktopClientId: clientId.trim());
    } catch (error) {
      if (context.mounted) {
        _showImportError(context, context.l10n.driveConnectError('$error'));
      }
    }
  }

  Future<String?> _configureDesktopOAuth(BuildContext context) async {
    final savedClientId = await repository.driveService
        .getSavedDesktopClientId();
    if (!context.mounted) return null;
    final controller = TextEditingController(text: savedClientId ?? '');
    final clientId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.configureGoogleDrive),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: dialogContext.l10n.desktopOAuthClientId,
            hintText: dialogContext.l10n.googleClientIdHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(dialogContext.l10n.saveAndConnect),
          ),
        ],
      ),
    );
    controller.dispose();
    if (clientId == null || clientId.isEmpty) return null;
    await repository.driveService.saveDesktopOAuthCredentials(
      clientId: clientId,
    );
    return clientId;
  }

  Future<void> _configureCatalogKeys(BuildContext context) async {
    final settings = repository.settings;
    final googleBooksController = TextEditingController(
      text: settings.googleBooksApiKey,
    );
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.googleBooks),
        content: TextField(
          controller: googleBooksController,
          decoration: InputDecoration(
            labelText: dialogContext.l10n.apiKeyOptional,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.save),
          ),
        ],
      ),
    );
    if (save == true) {
      await repository.updateSettings(
        settings.copyWith(googleBooksApiKey: googleBooksController.text.trim()),
      );
    }
    googleBooksController.dispose();
  }

  Future<void> _exportLibrary(BuildContext context) async {
    try {
      final snapshot = await repository.buildSnapshot(includeDeleted: false);
      final mediaAssets = <BackupMediaAsset>[];
      for (final book in snapshot.books) {
        for (final (kind, path) in [
          ('cover', book.localCoverPath),
          ('spine', book.localSpinePath),
        ]) {
          if (path == null) continue;
          final file = File(path);
          if (!await file.exists()) {
            throw FileSystemException(context.l10n.missingLocalImage, path);
          }
          mediaAssets.add(
            BackupMediaAsset(
              bookId: book.id,
              kind: kind,
              extension: p.extension(path),
              bytes: await file.readAsBytes(),
            ),
          );
        }
      }
      final bytes = ImportExportService.exportZip(
        snapshot: snapshot,
        mediaAssets: mediaAssets,
      );
      await FilePicker.saveFile(
        dialogTitle: context.l10n.saveReadlogExport,
        fileName: 'readlog_export.zip',
        bytes: bytes,
        mimeType: 'application/zip',
      );
    } on Exception catch (error) {
      if (context.mounted) {
        _showImportError(context, context.l10n.createBackupError('$error'));
      }
    } on ArgumentError catch (error) {
      if (context.mounted) {
        _showImportError(context, context.l10n.createBackupError('$error'));
      }
    }
  }

  Future<void> _importCsv(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'zip'],
    );
    if (!context.mounted) return;
    if (files.isEmpty) return;

    final file = files.single;
    if (file.path == null) {
      _showImportError(context, context.l10n.cannotAccessSelectedFile);
      return;
    }

    final Uint8List inputBytes;
    try {
      inputBytes = await File(file.path!).readAsBytes();
    } on FileSystemException {
      if (!context.mounted) return;
      _showImportError(context, context.l10n.cannotReadSelectedFile);
      return;
    }

    final ImportResult result;
    try {
      result = ImportExportService.parseImportFile(
        fileName: file.name,
        bytes: inputBytes,
        existingBooks: repository.books,
        shelves: repository.shelves,
      );
    } on FormatException catch (error) {
      if (!context.mounted) return;
      _showImportError(context, context.l10n.invalidFileError(error.message));
      return;
    }
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.importNamedFile(result.sourceName)),
        content: Text(
          result.isCompleteBackup
              ? dialogContext.l10n.completeBackupDetails(
                  result.backupSnapshot!.books.length,
                  result.backupSnapshot!.sessions.length,
                  result.backupSnapshot!.quotes.length,
                )
              : dialogContext.l10n.importBookCounts(
                  result.booksToAdd.length,
                  result.skippedDuplicates,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.import),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      if (result.backupSnapshot case final snapshot?) {
        await repository.importBackup(
          snapshot: snapshot,
          mediaAssets: result.mediaAssets,
        );
      } else {
        for (final book in result.booksToAdd) {
          await repository.upsertBook(book);
        }
      }
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showImportError(context, context.l10n.restoreBackupError('$error'));
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isCompleteBackup
              ? context.l10n.completeBackupRestored
              : context.l10n.importResultSummary(
                  result.sourceName,
                  result.booksToAdd.length,
                  result.skippedDuplicates,
                ),
        ),
      ),
    );
  }

  void _showImportError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _importKobo(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['sqlite', 'db'],
    );
    if (!context.mounted) return;
    if (files.isEmpty) return;
    final path = files.single.path;
    if (path == null) {
      _showImportError(context, context.l10n.cannotAccessKoboFile);
      return;
    }

    try {
      final result = KoboImportService.importFromFile(
        sqlitePath: path,
        existingBooks: repository.books,
        shelves: repository.shelves,
      );
      for (final book in result.booksToUpsert) {
        await repository.upsertBook(book, cacheCover: false);
      }
      for (final quote in result.quotesToInsert) {
        await repository.upsertQuoteNote(quote);
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.koboImportSummary(
              result.summary.booksMatchedOrAdded,
              result.summary.highlightsImported,
            ),
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      _showImportError(context, context.l10n.koboImportError('$error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.configuration)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                context.l10n.synchronization,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(repository.syncState.label),
                      subtitle: Text(
                        repository.syncError ??
                            (repository.driveAccount == null
                                ? context.l10n.driveNotConnected
                                : context.l10n.driveAccount(
                                    repository.driveAccount!.email,
                                  )),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed:
                                  repository.syncState ==
                                      SyncConnectionState.syncing
                                  ? null
                                  : () => repository.syncWithDrive(),
                              icon: const Icon(Icons.sync_rounded),
                              label: Text(context.l10n.sync),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: repository.driveAccount == null
                                ? () => _connectDrive(context)
                                : () => repository.disconnectGoogleDrive(),
                            child: Text(
                              repository.driveAccount == null
                                  ? context.l10n.connect
                                  : context.l10n.disconnect,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.library,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.upload_rounded),
                      title: Text(context.l10n.exportLibrary),
                      subtitle: Text(context.l10n.exportLibraryDescription),
                      onTap: () => _exportLibrary(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.download_rounded),
                      title: Text(context.l10n.importCsvZip),
                      subtitle: Text(context.l10n.importCsvZipDescription),
                      onTap: () => _importCsv(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(context.l10n.importKoboDatabase),
                      subtitle: Text(context.l10n.importKoboDescription),
                      onTap: () => _importKobo(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.searchServices,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: Text(context.l10n.catalogKeys),
                  subtitle: Text(context.l10n.googleBooksOptional),
                  onTap: () => _configureCatalogKeys(context),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.theme,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final preset in ReadlogTheme.presets)
                RadioListTile<String>(
                  title: Text(context.localizedThemePresetName(preset.id)),
                  value: preset.id,
                  groupValue: settings.themePreset,
                  onChanged: (value) {
                    if (value != null) {
                      repository.updateSettings(
                        settings.copyWith(themePreset: value),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
