import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class BackgroundSettingsScreen extends StatelessWidget {
  const BackgroundSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        return SettingsPage(
          title: context.l10n.backgrounds,
          children: [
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
        );
      },
    );
  }
}
