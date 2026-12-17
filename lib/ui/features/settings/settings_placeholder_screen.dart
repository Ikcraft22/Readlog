import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';
import 'settings_search_index.dart';

/// Destino provisional de las filas cuya pantalla se construye en su tarea J.
class SettingsPlaceholderScreen extends StatelessWidget {
  const SettingsPlaceholderScreen({
    super.key,
    required this.repository,
    required this.entryId,
  });

  final ReadlogRepository repository;
  final String entryId;

  @override
  Widget build(BuildContext context) {
    final entries = buildSettingsEntries(context, repository);
    final title = entries
        .where((entry) => entry.id == entryId)
        .map((entry) => entry.title)
        .firstOrNull;
    return SettingsPage(
      title: title ?? context.l10n.configuration,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Center(child: Text(context.l10n.settingsComingSoon)),
        ),
      ],
    );
  }
}
