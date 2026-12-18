import 'package:flutter/material.dart';

import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.settingsAbout,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(context.l10n.appName),
            subtitle: Text(context.l10n.appDescription),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.code),
            title: Text(context.l10n.licenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: context.l10n.appName,
              applicationVersion: context.l10n.appVersion,
            ),
          ),
        ),
      ],
    );
  }
}
