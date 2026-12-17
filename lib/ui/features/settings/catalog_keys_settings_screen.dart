import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class CatalogKeysSettingsScreen extends StatelessWidget {
  const CatalogKeysSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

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

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.catalogKeys,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.key_outlined),
            title: Text(context.l10n.catalogKeys),
            subtitle: Text(context.l10n.googleBooksOptional),
            onTap: () => _configureCatalogKeys(context),
          ),
        ),
      ],
    );
  }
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
