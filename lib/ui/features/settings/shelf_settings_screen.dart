import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/shelf_display_controls.dart';
import 'settings_common.dart';
import 'shelf_display_preview.dart';

class ShelfSettingsScreen extends StatelessWidget {
  const ShelfSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        return SettingsPage(
          title: context.l10n.shelvesAndDisplay,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.shelfPreview,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ShelfDisplayPreview(repository: repository),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ShelfDisplayControls(
                  settings: settings,
                  onChanged: repository.updateSettings,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
