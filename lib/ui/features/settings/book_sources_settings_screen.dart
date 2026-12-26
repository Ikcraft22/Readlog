import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book_source.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

/// Configuración → Fuentes de libros: activa/desactiva las fuentes del
/// buscador de libros gratuitos, añade fuentes personales (`site:`) y
/// guarda las credenciales de Google Custom Search.
class BookSourcesSettingsScreen extends StatelessWidget {
  const BookSourcesSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  Future<void> _setEnabled(BookSource source, bool enabled) {
    final settings = repository.settings;
    return repository.updateSettings(
      settings.copyWith(
        bookSources: [
          for (final item in settings.bookSources)
            item.id == source.id ? item.copyWith(enabled: enabled) : item,
        ],
      ),
    );
  }

  Future<void> _remove(BookSource source) {
    final settings = repository.settings;
    return repository.updateSettings(
      settings.copyWith(
        bookSources: [
          for (final item in settings.bookSources)
            if (item.id != source.id) item,
        ],
      ),
    );
  }

  Future<void> _addSource(BuildContext context) async {
    final l10n = context.l10n;
    final result = await showDialog<BookSource>(
      context: context,
      builder: (_) => _AddSourceDialog(
        title: l10n.addBookSource,
        nameLabel: l10n.sourceNameLabel,
        domainLabel: l10n.sourceDomainLabel,
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.save,
      ),
    );
    if (result == null) return;
    final settings = repository.settings;
    await repository.updateSettings(
      settings.copyWith(
        bookSources: [...settings.bookSources, result],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.bookSources,
      children: [
        Card(
          child: Column(
            children: [
              for (final source in repository.settings.bookSources)
                _SourceTile(
                  source: source,
                  onChanged: (enabled) => _setEnabled(source, enabled),
                  onDelete: source.isCustom
                      ? () => _remove(source)
                      : null,
                ),
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: Text(context.l10n.addBookSource),
                onTap: () => _addSource(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _GoogleCseCard(repository: repository),
      ],
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.source,
    required this.onChanged,
    required this.onDelete,
  });

  final BookSource source;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kindLabel = source.kind == BookSourceKind.api
        ? l10n.sourceKindApi
        : l10n.sourceKindSite;
    final leading = Icon(
      source.kind == BookSourceKind.api
          ? Icons.api_rounded
          : Icons.travel_explore_rounded,
    );
    final title = Text(source.name);
    final subtitle = Text('${source.domain} · $kindLabel');
    if (onDelete != null) {
      return ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: onDelete,
            ),
            Switch(value: source.enabled, onChanged: onChanged),
          ],
        ),
      );
    }
    return SwitchListTile(
      secondary: leading,
      title: title,
      subtitle: subtitle,
      value: source.enabled,
      onChanged: onChanged,
    );
  }
}

class _GoogleCseCard extends StatelessWidget {
  const _GoogleCseCard({required this.repository});

  final ReadlogRepository repository;

  Future<void> _edit(
    BuildContext context, {
    required String title,
    required String label,
    required String initial,
    required Future<void> Function(String value) apply,
  }) async {
    final l10n = context.l10n;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _TextEntryDialog(
        title: title,
        label: label,
        initialText: initial,
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.save,
      ),
    );
    if (value == null) return;
    await apply(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = repository.settings;
    final configured = settings.googleCseApiKey.isNotEmpty &&
        settings.googleCseCx.isNotEmpty;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.search_rounded),
            title: Text(l10n.googleCseTitle),
            subtitle: Text(
              configured
                  ? l10n.googleCseConfigured
                  : l10n.googleCseNotConfigured,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.googleCseExplanation,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          ListTile(
            dense: true,
            title: Text(l10n.googleCseApiKey),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _edit(
              context,
              title: l10n.googleCseApiKey,
              label: l10n.apiKeyOptional,
              initial: settings.googleCseApiKey,
              apply: (value) => repository.updateSettings(
                settings.copyWith(googleCseApiKey: value),
              ),
            ),
          ),
          ListTile(
            dense: true,
            title: Text(l10n.googleCseCx),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _edit(
              context,
              title: l10n.googleCseCx,
              label: l10n.googleCseCx,
              initial: settings.googleCseCx,
              apply: (value) => repository.updateSettings(
                settings.copyWith(googleCseCx: value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddSourceDialog extends StatefulWidget {
  const _AddSourceDialog({
    required this.title,
    required this.nameLabel,
    required this.domainLabel,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String nameLabel;
  final String domainLabel;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_AddSourceDialog> createState() => _AddSourceDialogState();
}

class _AddSourceDialogState extends State<_AddSourceDialog> {
  final _nameCtrl = TextEditingController();
  final _domainCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _domainCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    var domain = _domainCtrl.text.trim().toLowerCase();
    if (name.isEmpty || domain.isEmpty) {
      setState(() => _error = context.l10n.sourceFieldsRequired);
      return;
    }
    // Acepta «dominio.com», «www.dominio.com» o una URL completa.
    domain = domain
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceFirst(RegExp(r'^www\.'), '')
        .split('/').first;
    if (!RegExp(r'^[a-z0-9.-]+\.[a-z]{2,}$').hasMatch(domain)) {
      setState(() => _error = context.l10n.sourceDomainInvalid);
      return;
    }
    Navigator.pop(
      context,
      BookSource(
        id: const Uuid().v4(),
        name: name,
        domain: domain,
        kind: BookSourceKind.site,
        isCustom: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            decoration: InputDecoration(labelText: widget.nameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _domainCtrl,
            decoration: InputDecoration(
              labelText: widget.domainLabel,
              hintText: 'ejemplo.com',
            ),
            keyboardType: TextInputType.url,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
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
