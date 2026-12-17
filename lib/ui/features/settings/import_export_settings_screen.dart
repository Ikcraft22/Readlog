import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/import_export_service.dart';
import '../../../data/services/kobo_import_service_platform.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class ImportExportSettingsScreen extends StatelessWidget {
  const ImportExportSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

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
      showSettingsMessage(context, context.l10n.invalidFileError(error.message));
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

  Future<void> _importKobo(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['sqlite', 'db'],
    );
    if (!context.mounted) return;
    if (files.isEmpty) return;
    final path = files.single.path;
    if (path == null) {
      showSettingsMessage(context, context.l10n.cannotAccessKoboFile);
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
      showSettingsMessage(context, context.l10n.koboImportError('$error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.importExport,
      children: [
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
      ],
    );
  }
}
