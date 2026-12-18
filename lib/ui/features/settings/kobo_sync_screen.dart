import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/kobo_import_service_platform.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class KoboSyncScreen extends StatelessWidget {
  const KoboSyncScreen({super.key, required this.repository});

  final ReadlogRepository repository;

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
    final l10n = context.l10n;
    return SettingsPage(
      title: l10n.settingsKoboSync,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.koboSyncImportOnlyTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(l10n.koboSyncImportOnlyDescription),
                const SizedBox(height: 16),
                Text(
                  l10n.koboSyncStepsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _buildStep(context, '1', l10n.koboSyncStep1),
                _buildStep(context, '2', l10n.koboSyncStep2),
                _buildStep(context, '3', l10n.koboSyncStep3),
                _buildStep(context, '4', l10n.koboSyncStep4),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _importKobo(context),
                  icon: const Icon(Icons.upload_file),
                  label: Text(l10n.importKoboDatabase),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep(BuildContext context, String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
