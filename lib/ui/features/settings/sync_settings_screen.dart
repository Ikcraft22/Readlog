import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/google_drive_sync_service.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class SyncSettingsScreen extends StatelessWidget {
  const SyncSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  Future<void> _connectDrive(BuildContext context) async {
    if (kIsWeb) {
      showSettingsMessage(context, context.l10n.driveAvailablePlatforms);
      return;
    }

    if (Platform.isAndroid || Platform.isIOS) {
      try {
        await repository.connectGoogleDrive();
      } catch (error) {
        if (context.mounted) {
          showSettingsMessage(
            context,
            context.l10n.driveConnectError('$error'),
          );
        }
      }

      return;
    }
    if (!Platform.isWindows) {
      showSettingsMessage(context, context.l10n.driveUnsupportedPlatform);
      return;
    }

    var clientId = await repository.driveService.getSavedDesktopClientId();
    if (clientId == null || clientId.trim().isEmpty) {
      if (!context.mounted) return;
      clientId = await _configureDesktopOAuth(context);
    }
    if (clientId == null || clientId.trim().isEmpty || !context.mounted) return;
    try {
      await repository.connectGoogleDrive(desktopClientId: clientId.trim());
    } catch (error) {
      if (context.mounted) {
        showSettingsMessage(context, context.l10n.driveConnectError('$error'));
      }
    }
  }

  Future<String?> _configureDesktopOAuth(BuildContext context) async {
    final savedClientId = await repository.driveService
        .getSavedDesktopClientId();
    if (!context.mounted) return null;
    final credentials = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => _DesktopOAuthDialog(
        title: dialogContext.l10n.configureGoogleDrive,
        clientIdLabel: dialogContext.l10n.desktopOAuthClientId,
        clientIdHint: dialogContext.l10n.googleClientIdHint,
        clientSecretLabel: dialogContext.l10n.desktopOAuthClientSecret,
        initialClientId: savedClientId ?? '',
        cancelLabel: dialogContext.l10n.cancel,
        confirmLabel: dialogContext.l10n.saveAndConnect,
      ),
    );
    if (credentials == null || credentials.$1.isEmpty) return null;
    await repository.driveService.saveDesktopOAuthCredentials(
      clientId: credentials.$1,
      clientSecret: credentials.$2,
    );
    return credentials.$1;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) => SettingsPage(
        title: context.l10n.synchronization,
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(repository.syncState.label),
                  subtitle: Text(
                    repository.syncError ??
                        (repository.driveAccount == null
                            ? context.l10n.driveNotConnected
                            : context.l10n.driveAccount(
                                repository.driveAccount!.email,
                              )),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              repository.syncState ==
                                  SyncConnectionState.syncing
                              ? null
                              : () => repository.syncWithDrive(),
                          icon: const Icon(Icons.sync_rounded),
                          label: Text(context.l10n.sync),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: repository.driveAccount == null
                            ? () => _connectDrive(context)
                            : () => repository.disconnectGoogleDrive(),
                        child: Text(
                          repository.driveAccount == null
                              ? context.l10n.connect
                              : context.l10n.disconnect,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopOAuthDialog extends StatefulWidget {
  const _DesktopOAuthDialog({
    required this.title,
    required this.clientIdLabel,
    required this.clientIdHint,
    required this.clientSecretLabel,
    required this.initialClientId,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String clientIdLabel;
  final String clientIdHint;
  final String clientSecretLabel;
  final String initialClientId;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_DesktopOAuthDialog> createState() => _DesktopOAuthDialogState();
}

class _DesktopOAuthDialogState extends State<_DesktopOAuthDialog> {
  late final TextEditingController _clientId;
  final _clientSecret = TextEditingController();

  @override
  void initState() {
    super.initState();
    _clientId = TextEditingController(text: widget.initialClientId);
  }

  @override
  void dispose() {
    _clientId.dispose();
    _clientSecret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _clientId,
            autofocus: true,
            decoration: InputDecoration(
              labelText: widget.clientIdLabel,
              hintText: widget.clientIdHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _clientSecret,
            obscureText: true,
            decoration: InputDecoration(labelText: widget.clientSecretLabel),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.cancelLabel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, (
          _clientId.text.trim(),
          _clientSecret.text.trim(),
        )),
        child: Text(widget.confirmLabel),
      ),
    ],
  );
}
