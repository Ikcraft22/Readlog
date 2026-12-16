import 'package:go_router/go_router.dart';

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path/path.dart' as p;

import 'data/repositories/readlog_repository.dart';
import 'data/services/book_search_service.dart';
import 'data/services/google_drive_sync_service.dart';
import 'data/services/import_export_service.dart';
import 'data/services/kobo_import_service_platform.dart';
import 'data/services/reading_reminder_service.dart';
import 'core/constants/catalogs.dart';
import 'domain/models/goal_and_profile.dart';
import 'l10n/context_localizations.dart';
import 'ui/core/theme/readlog_theme.dart';
import 'ui/core/widgets/responsive_scaffold.dart';
import 'ui/core/widgets/shelf_style_controls.dart';
import 'ui/features/add_book/add_book_screens.dart';
import 'ui/features/book_detail/book_detail_screen.dart';
import 'ui/features/library/library_collections_screens.dart';
import 'ui/features/library/library_screen.dart';
import 'ui/features/library/shelf_detail_screen.dart';
import 'ui/features/profile/goals_screen.dart';
import 'ui/features/profile/profile_screen.dart';
import 'ui/features/settings/account_screen.dart';
import 'ui/features/settings/notifications_screen.dart';
import 'ui/features/settings/settings_index_screen.dart';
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
          builder: (_, __) => SettingsIndexScreen(repository: repository),
        ),
        GoRoute(
          path: '/settings/account',
          builder: (_, __) => AccountScreen(repository: repository),
        ),
        GoRoute(
          path: '/settings/notifications',
          builder: (_, __) => NotificationsScreen(repository: repository),
        ),
        GoRoute(
          path: '/settings/legacy',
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

class _ThemeColorPickerDialog extends StatefulWidget {
  const _ThemeColorPickerDialog({
    required this.title,
    required this.initialColor,
  });

  final String title;
  final int initialColor;

  @override
  State<_ThemeColorPickerDialog> createState() =>
      _ThemeColorPickerDialogState();
}

class _ThemeColorPickerDialogState extends State<_ThemeColorPickerDialog> {
  late final TextEditingController _controller;
  String? _inputError;

  static const _palette = [
    0xFF0E1117,
    0xFF171C26,
    0xFFF8F4EC,
    0xFFFFFFFF,
    0xFF2B241E,
    0xFFE6EAF2,
    0xFF6C8EF5,
    0xFFF4A261,
    0xFF52B788,
    0xFFB388EB,
    0xFFE76F51,
    0xFF4ECDC4,
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialColor.toRadixString(16).padLeft(8, '0').substring(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveColor() {
    final value = _controller.text.trim();
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(value)) {
      setState(() => _inputError = context.l10n.invalidHexColor);
      return;
    }
    final parsed = int.parse(value, radix: 16);
    Navigator.pop(context, value.length == 6 ? 0xFF000000 | parsed : parsed);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: context.l10n.hexColor,
              prefixText: '#',
              errorText: _inputError,
            ),
            maxLength: 8,
          ),
          SizedBox(
            height: 168,
            child: GridView.count(
              crossAxisCount: 4,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final color in _palette)
                  IconButton(
                    tooltip: '#${color.toRadixString(16).toUpperCase()}',
                    onPressed: () => Navigator.pop(context, color),
                    icon: Icon(Icons.circle, color: Color(color)),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _saveColor, child: Text(context.l10n.apply)),
    ],
  );
}

class _TextEntryDialog extends StatefulWidget {
  const _TextEntryDialog({
    required this.title,
    required this.label,
    required this.initialText,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String label;
  final String initialText;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_TextEntryDialog> createState() => _TextEntryDialogState();
}

class _TextEntryDialogState extends State<_TextEntryDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: InputDecoration(labelText: widget.label),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.cancelLabel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text.trim()),
        child: Text(widget.confirmLabel),
      ),
    ],
  );
}

class _DesktopOAuthDialog extends StatefulWidget {
  const _DesktopOAuthDialog({
    required this.title,
    required this.clientIdLabel,
    required this.clientIdHint,
    required this.clientSecretLabel,
    required this.initialClientId,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String clientIdLabel;
  final String clientIdHint;
  final String clientSecretLabel;
  final String initialClientId;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_DesktopOAuthDialog> createState() => _DesktopOAuthDialogState();
}

class _DesktopOAuthDialogState extends State<_DesktopOAuthDialog> {
  late final TextEditingController _clientId;
  final _clientSecret = TextEditingController();

  @override
  void initState() {
    super.initState();
    _clientId = TextEditingController(text: widget.initialClientId);
  }

  @override
  void dispose() {
    _clientId.dispose();
    _clientSecret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _clientId,
            autofocus: true,
            decoration: InputDecoration(
              labelText: widget.clientIdLabel,
              hintText: widget.clientIdHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _clientSecret,
            obscureText: true,
            decoration: InputDecoration(labelText: widget.clientSecretLabel),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.cancelLabel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, (
          _clientId.text.trim(),
          _clientSecret.text.trim(),
        )),
        child: Text(widget.confirmLabel),
      ),
    ],
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    this.reminderScheduler,
  });

  final ReadlogRepository repository;
  final ReadingReminderScheduler? reminderScheduler;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ReadlogRepository get repository => widget.repository;

  String _searchQuery = '';
  int? _readingSpeedDraft;

  bool _matchesSettings(String query, List<String> terms) =>
      query.isEmpty || terms.any((term) => term.toLowerCase().contains(query));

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
    final credentials = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => _DesktopOAuthDialog(
        title: dialogContext.l10n.configureGoogleDrive,
        clientIdLabel: dialogContext.l10n.desktopOAuthClientId,
        clientIdHint: dialogContext.l10n.googleClientIdHint,
        clientSecretLabel: dialogContext.l10n.desktopOAuthClientSecret,
        initialClientId: savedClientId ?? '',
        cancelLabel: dialogContext.l10n.cancel,
        confirmLabel: dialogContext.l10n.saveAndConnect,
      ),
    );
    if (credentials == null || credentials.$1.isEmpty) return null;
    await repository.driveService.saveDesktopOAuthCredentials(
      clientId: credentials.$1,
      clientSecret: credentials.$2,
    );
    return credentials.$1;
  }

  Future<void> _configureCatalogKeys(BuildContext context) async {
    final settings = repository.settings;
    final newKey = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _TextEntryDialog(
        title: dialogContext.l10n.googleBooks,
        label: dialogContext.l10n.apiKeyOptional,
        initialText: settings.googleBooksApiKey,
        cancelLabel: dialogContext.l10n.cancel,
        confirmLabel: dialogContext.l10n.save,
      ),
    );
    if (newKey != null) {
      await repository.updateSettings(
        settings.copyWith(googleBooksApiKey: newKey),
      );
    }
  }

  Future<void> _exportLibrary(BuildContext context) async {
    final l10n = context.l10n;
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
            throw FileSystemException(l10n.missingLocalImage, path);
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
        dialogTitle: l10n.saveReadlogExport,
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

  Future<void> _editThemeColor(
    BuildContext context,
    AppSettings settings,
    int colorIndex,
  ) async {
    final colorLabels = [
      context.l10n.themeBackgroundColor,
      context.l10n.themeSurfaceColor,
      context.l10n.themeAccentColor,
      context.l10n.themeTextColor,
    ];
    final colors = settings.customColors.length == 4
        ? settings.customColors
        : const [0xFF0E1117, 0xFF171C26, 0xFF6C8EF5, 0xFFE6EAF2];
    final selectedColor = await showDialog<int>(
      context: context,
      builder: (_) => _ThemeColorPickerDialog(
        title: colorLabels[colorIndex],
        initialColor: colors[colorIndex],
      ),
    );
    if (selectedColor == null || !context.mounted) return;

    final updatedColors = List<int>.of(colors)..[colorIndex] = selectedColor;
    await repository.updateSettings(
      settings.copyWith(
        themePreset: 'custom',
        customColors: updatedColors,
        isDarkMode: colorIndex == 0
            ? Color(selectedColor).computeLuminance() < 0.5
            : settings.isDarkMode,
      ),
    );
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

  ReadingReminderScheduler get _scheduler =>
      widget.reminderScheduler ?? ReadingReminderService.instance;

  static const MethodChannel _appSettingsChannel = MethodChannel(
    'readlog/app_settings',
  );

  Future<void> _openBatteryOptimizationSettings() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _appSettingsChannel.invokeMethod<bool>('openBatteryOptimization');
    } catch (_) {
      // El canal nativo puede no existir en tests o en builds antiguos.
    }
  }

  Future<void> _showBatteryOptimizationNotice(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.reminderBatteryTitle),
        content: Text(dialogContext.l10n.reminderBatteryMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.reminderBatteryDismiss),
          ),
          FilledButton(
            onPressed: () async {
              await _openBatteryOptimizationSettings();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(dialogContext.l10n.reminderBatteryOpenSettings),
          ),
        ],
      ),
    );
  }

  bool get _remindersSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _toggleReminders(BuildContext context, bool enabled) async {
    final settings = repository.settings;
    if (enabled) {
      final granted = await _scheduler.requestPermission();
      if (!context.mounted) return;
      if (!granted) {
        _showImportError(context, context.l10n.readingReminderPermissionDenied);
        return;
      }
    }
    await repository.updateSettings(
      settings.copyWith(remindersEnabled: enabled),
    );
    if (enabled && context.mounted) {
      await _showBatteryOptimizationNotice(context);
    }
  }

  Future<void> _toggleReminderDay(int day) async {
    final settings = repository.settings;
    final days = settings.reminderDays.toSet();
    if (!days.remove(day)) days.add(day);
    await repository.updateSettings(
      settings.copyWith(reminderDays: days.toList()..sort()),
    );
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final settings = repository.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked == null) return;
    await repository.updateSettings(
      settings.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final query = _searchQuery.trim().toLowerCase();
        final speed = _readingSpeedDraft ?? settings.readingSpeedPagesPerHour;
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.configuration)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const ValueKey('settings-search'),
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  labelText: context.l10n.searchSettings,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.l10n.clearSearch,
                          onPressed: () => setState(() => _searchQuery = ''),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              if (_matchesSettings(query, [
                context.l10n.synchronization,
                'drive',
                'cuenta',
                'sincronizar',
              ])) ...[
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
              ],
              if (_matchesSettings(query, [
                context.l10n.library,
                context.l10n.exportLibrary,
                context.l10n.importCsvZip,
                context.l10n.importKoboDatabase,
              ])) ...[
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
              ],
              if (_matchesSettings(query, [
                context.l10n.searchServices,
                context.l10n.catalogKeys,
                context.l10n.googleBooks,
              ])) ...[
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
              ],
              if (_matchesSettings(query, [
                context.l10n.theme,
                context.l10n.customTheme,
                context.l10n.themeBackgroundColor,
                context.l10n.themeSurfaceColor,
                context.l10n.themeAccentColor,
                context.l10n.themeTextColor,
                ...ReadlogTheme.presets.map(
                  (preset) => context.localizedThemePresetName(preset.id),
                ),
              ])) ...[
                Text(
                  context.l10n.theme,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: RadioGroup<String>(
                    groupValue: settings.themePreset,
                    onChanged: (value) {
                      if (value != null) {
                        repository.updateSettings(
                          settings.copyWith(themePreset: value),
                        );
                      }
                    },
                    child: Column(
                      children: [
                        for (final preset in ReadlogTheme.presets)
                          RadioListTile<String>(
                            title: Text(
                              context.localizedThemePresetName(preset.id),
                            ),
                            value: preset.id,
                          ),
                        RadioListTile<String>(
                          title: Text(context.l10n.customTheme),
                          value: 'custom',
                        ),
                        for (final (index, label) in [
                          context.l10n.themeBackgroundColor,
                          context.l10n.themeSurfaceColor,
                          context.l10n.themeAccentColor,
                          context.l10n.themeTextColor,
                        ].indexed)
                          ListTile(
                            key: ValueKey('theme-color-$index'),
                            title: Text(label),
                            trailing: CircleAvatar(
                              backgroundColor: Color(
                                settings.customColors.length == 4
                                    ? settings.customColors[index]
                                    : const [
                                        0xFF0E1117,
                                        0xFF171C26,
                                        0xFF6C8EF5,
                                        0xFFE6EAF2,
                                      ][index],
                              ),
                            ),
                            onTap: () =>
                                _editThemeColor(context, settings, index),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_matchesSettings(query, [
                context.l10n.backgrounds,
                context.l10n.backgroundPattern,
                context.l10n.backgroundNone,
                context.l10n.backgroundDots,
                context.l10n.backgroundLines,
                context.l10n.backgroundPaper,
              ])) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.backgrounds,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DropdownButtonFormField<String>(
                      key: const ValueKey('background-pattern'),
                      initialValue: settings.backgroundPattern,
                      decoration: InputDecoration(
                        labelText: context.l10n.backgroundPattern,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'none',
                          child: Text(context.l10n.backgroundNone),
                        ),
                        DropdownMenuItem(
                          value: 'dots',
                          child: Text(context.l10n.backgroundDots),
                        ),
                        DropdownMenuItem(
                          value: 'lines',
                          child: Text(context.l10n.backgroundLines),
                        ),
                        DropdownMenuItem(
                          value: 'paper',
                          child: Text(context.l10n.backgroundPaper),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          repository.updateSettings(
                            settings.copyWith(backgroundPattern: value),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
              if (_matchesSettings(query, [
                context.l10n.bookshelfSettings,
                context.l10n.shelfWoodLabel,
                context.l10n.shelfLightingLabel,
                context.l10n.shelfWallLabel,
                'madera',
                'luz',
                'pared',
                'estantería',
              ])) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.bookshelfSettings,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ShelfStyleControls(
                      settings: settings,
                      onChanged: repository.updateSettings,
                    ),
                  ),
                ),
              ],
              if (_matchesSettings(query, [
                context.l10n.readingSpeed,
                context.l10n.readingSpeedAdjustment,
                ...ReadlogCatalogs.readingSpeedPresets.map(
                  (preset) => preset.label,
                ),
              ])) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.readingSpeed,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.pagesPerHour('$speed'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final preset
                                in ReadlogCatalogs.readingSpeedPresets)
                              ChoiceChip(
                                key: ValueKey(
                                  'reading-speed-${preset.pagesPerHour}',
                                ),
                                label: Text('${preset.pagesPerHour}'),
                                selected: speed == preset.pagesPerHour,
                                onSelected: (_) async {
                                  await repository.updateSettings(
                                    settings.copyWith(
                                      readingSpeedPagesPerHour:
                                          preset.pagesPerHour,
                                    ),
                                  );
                                  if (mounted) {
                                    setState(() => _readingSpeedDraft = null);
                                  }
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(context.l10n.readingSpeedAdjustment),
                        Slider(
                          key: const ValueKey('reading-speed-slider'),
                          min: 10,
                          max: 120,
                          divisions: 110,
                          value: speed.clamp(10, 120).toDouble(),
                          label: '$speed',
                          onChanged: (value) => setState(
                            () => _readingSpeedDraft = value.round(),
                          ),
                          onChangeEnd: (value) async {
                            await repository.updateSettings(
                              settings.copyWith(
                                readingSpeedPagesPerHour: value.round(),
                              ),
                            );
                            if (mounted) {
                              setState(() => _readingSpeedDraft = null);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_remindersSupported &&
                  _matchesSettings(query, [
                    context.l10n.readingReminders,
                    'recordatorios',
                    'notificaciones',
                  ])) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.readingReminders,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        key: const ValueKey('reading-reminders-enabled'),
                        title: Text(context.l10n.readingReminders),
                        subtitle: Text(
                          context.l10n.readingRemindersDescription,
                        ),
                        value: settings.remindersEnabled,
                        onChanged: (value) => _toggleReminders(context, value),
                      ),
                      ListTile(
                        key: const ValueKey('reading-reminder-time'),
                        leading: const Icon(Icons.schedule_rounded),
                        title: Text(context.l10n.readingReminderTime),
                        trailing: Text(
                          TimeOfDay(
                            hour: settings.reminderHour,
                            minute: settings.reminderMinute,
                          ).format(context),
                        ),
                        onTap: () => _pickReminderTime(context),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (final (day, label) in [
                              (DateTime.monday, context.l10n.monday),
                              (DateTime.tuesday, context.l10n.tuesday),
                              (DateTime.wednesday, context.l10n.wednesday),
                              (DateTime.thursday, context.l10n.thursday),
                              (DateTime.friday, context.l10n.friday),
                              (DateTime.saturday, context.l10n.saturday),
                              (DateTime.sunday, context.l10n.sunday),
                            ])
                              FilterChip(
                                key: ValueKey('reading-reminder-day-$day'),
                                label: Text(label),
                                selected: settings.reminderDays.contains(day),
                                onSelected: (_) => _toggleReminderDay(day),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
