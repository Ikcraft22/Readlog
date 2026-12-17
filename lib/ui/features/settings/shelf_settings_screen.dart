import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/widgets/shelf_style_controls.dart';
import 'settings_common.dart';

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
          title: context.l10n.bookshelfSettings,
          children: [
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
        );
      },
    );
  }
}
