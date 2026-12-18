import 'package:flutter/material.dart';

import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';
import 'settings_screen.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.appVersionLoader});

  /// Permite sustituir la lectura de la versión en las pruebas.
  final AppVersionLoader? appVersionLoader;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<String?> _version = _readVersion();

  Future<String?> _readVersion() async {
    try {
      return await (widget.appVersionLoader ?? loadAppVersion)();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.settingsAbout,
      children: [
        FutureBuilder<String?>(
          future: _version,
          builder: (context, snapshot) {
            final version = snapshot.data;
            return Column(
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(context.l10n.appName),
                    subtitle: Text(context.l10n.appDescription),
                  ),
                ),
                if (version != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.tag),
                      title: Text(context.l10n.settingsVersion(version)),
                    ),
                  ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.code),
                    title: Text(context.l10n.licenses),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: context.l10n.appName,
                      applicationVersion: version,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
