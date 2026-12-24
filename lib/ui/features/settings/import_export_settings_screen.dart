import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/import_export_service.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

/// Plataformas desde las que se puede importar la biblioteca.
enum _ImportPlatform { goodreads, storyGraph, bookmory, readlog }

class ImportExportSettingsScreen extends StatefulWidget {
  const ImportExportSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ImportExportSettingsScreen> createState() =>
      _ImportExportSettingsScreenState();
}

class _ImportExportSettingsScreenState
    extends State<ImportExportSettingsScreen> {
  ReadlogRepository get repository => widget.repository;

  /// Por defecto se exporta todo; el usuario puede excluir grupos.
  final Set<ExportGroup> _groups = ExportGroup.values.toSet();

  Future<void> _exportLibrary(BuildContext context) async {
    final l10n = context.l10n;
    try {
      final snapshot = ImportExportService.filterSnapshot(
        await repository.buildSnapshot(includeDeleted: false),
        _groups,
      );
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
        showSettingsMessage(context, context.l10n.createBackupError('$error'));
      }
    } on ArgumentError catch (error) {
      if (context.mounted) {
        showSettingsMessage(context, context.l10n.createBackupError('$error'));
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
      showSettingsMessage(context, context.l10n.cannotAccessSelectedFile);
      return;
    }

    final Uint8List inputBytes;
    try {
      inputBytes = await File(file.path!).readAsBytes();
    } on FileSystemException {
      if (!context.mounted) return;
      showSettingsMessage(context, context.l10n.cannotReadSelectedFile);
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
      showSettingsMessage(
        context,
        context.l10n.invalidFileError(error.message),
      );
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
      showSettingsMessage(context, context.l10n.restoreBackupError('$error'));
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

  String _platformTitle(BuildContext context, _ImportPlatform platform) =>
      switch (platform) {
        _ImportPlatform.goodreads => context.l10n.importFromGoodreads,
        _ImportPlatform.storyGraph => context.l10n.importFromStoryGraph,
        _ImportPlatform.bookmory => context.l10n.importFromBookmory,
        _ImportPlatform.readlog => context.l10n.importFromReadlog,
      };

  String _platformSubtitle(BuildContext context, _ImportPlatform platform) =>
      switch (platform) {
        _ImportPlatform.goodreads => context.l10n.importGoodreadsSubtitle,
        _ImportPlatform.storyGraph => context.l10n.importStoryGraphSubtitle,
        _ImportPlatform.bookmory => context.l10n.importBookmorySubtitle,
        _ImportPlatform.readlog => context.l10n.importReadlogSubtitle,
      };

  String _platformInstructions(
    BuildContext context,
    _ImportPlatform platform,
  ) => switch (platform) {
    _ImportPlatform.goodreads => context.l10n.importInstructionsGoodreads,
    _ImportPlatform.storyGraph => context.l10n.importInstructionsStoryGraph,
    _ImportPlatform.bookmory => context.l10n.importInstructionsBookmory,
    _ImportPlatform.readlog => context.l10n.importInstructionsReadlog,
  };

  IconData _platformIcon(_ImportPlatform platform) => switch (platform) {
    _ImportPlatform.goodreads => Icons.menu_book_outlined,
    _ImportPlatform.storyGraph => Icons.auto_stories_outlined,
    _ImportPlatform.bookmory => Icons.import_contacts_outlined,
    _ImportPlatform.readlog => Icons.archive_outlined,
  };

  /// Hoja con las instrucciones de la plataforma y el botón para elegir el
  /// archivo. Todos los CSV/ZIP pasan por el mismo selector y el analizador
  /// detecta el origen.
  Future<void> _showPlatformSheet(
    BuildContext context,
    _ImportPlatform platform,
  ) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _platformTitle(sheetContext, platform),
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(_platformInstructions(sheetContext, platform)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.file_open_outlined),
                label: Text(l10n.selectFile),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _importCsv(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String groupLabel(ExportGroup group) => switch (group) {
      ExportGroup.books => l10n.exportGroupBooks,
      ExportGroup.reading => l10n.exportGroupReading,
      ExportGroup.library => l10n.exportGroupLibrary,
      ExportGroup.account => l10n.exportGroupAccount,
    };
    return SettingsPage(
      title: l10n.importExport,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l10n.exportSection.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.exportContentsNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              for (final group in ExportGroup.values)
                Builder(
                  builder: (context) {
                    // Las citas, sesiones y metas necesitan sus libros: con
                    // Lectura activa, Libros va siempre incluida.
                    final booksForced =
                        group == ExportGroup.books &&
                        _groups.contains(ExportGroup.reading);
                    return CheckboxListTile(
                      key: ValueKey('export-group-${group.name}'),
                      title: Text(groupLabel(group)),
                      value: booksForced || _groups.contains(group),
                      onChanged: booksForced
                          ? null
                          : (checked) => setState(() {
                              if (checked ?? false) {
                                _groups.add(group);
                                if (group == ExportGroup.reading) {
                                  _groups.add(ExportGroup.books);
                                }
                              } else {
                                _groups.remove(group);
                              }
                            }),
                    );
                  },
                ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.upload_rounded),
                title: Text(l10n.exportLibrary),
                subtitle: Text(l10n.exportLibraryDescription),
                enabled: _groups.isNotEmpty,
                onTap: () => _exportLibrary(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l10n.importSection.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              for (final platform in _ImportPlatform.values) ...[
                ListTile(
                  leading: Icon(_platformIcon(platform)),
                  title: Text(_platformTitle(context, platform)),
                  subtitle: Text(_platformSubtitle(context, platform)),
                  onTap: () => _showPlatformSheet(context, platform),
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.tablet_outlined),
                title: Text(l10n.settingsKoboSync),
                subtitle: Text(l10n.importKoboDescription),
                onTap: () => context.push('/settings/kobo-sync'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
