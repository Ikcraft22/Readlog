import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/google_drive_sync_service.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Pantalla de Cuenta (J2).
/// Editar foto, nombre, usuario, biografía; Drive; cerrar sesión; eliminar datos.
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.repository,
  });

  final ReadlogRepository repository;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  ReadlogRepository get repository => widget.repository;

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  Uint8List? _avatarBytes;
  String? _avatarExtension;
  bool _isSaving = false;
  bool _isPickingAvatar = false;

  @override
  void initState() {
    super.initState();
    final profile = repository.profile;
    _nameController = TextEditingController(text: profile.displayName);
    _usernameController = TextEditingController(text: profile.username);
    _bioController = TextEditingController(text: profile.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _selectAvatar() async {
    setState(() => _isPickingAvatar = true);
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const FormatException('El archivo seleccionado no contiene datos.');
      }
      setState(() {
        _avatarBytes = bytes;
        _avatarExtension = file.extension == null ? '.img' : '.${file.extension}';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profilePhotoError(error.toString()))),
      );
    } finally {
      if (mounted) setState(() => _isPickingAvatar = false);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      var avatarPath = repository.profile.avatarPath;
      if (_avatarBytes case final bytes?) {
        avatarPath = await repository.coverService.persistProfileAvatar(
          bytes,
          extension: _avatarExtension ?? '.img',
        );
      }
      await repository.updateProfile(
        repository.profile.copyWith(
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          bio: _bioController.text.trim(),
          avatarPath: avatarPath,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.profileSaved)),
        );
        context.pop();
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileSaveError(error.toString()))),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _disconnectDrive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(dialogContext)!.disconnect),
        content: Text(AppLocalizations.of(dialogContext)!.driveDisconnectConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(dialogContext)!.disconnect),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await repository.disconnectGoogleDrive();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.driveDisconnected)),
      );
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(dialogContext)!.signOut),
        content: Text(AppLocalizations.of(dialogContext)!.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(dialogContext)!.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await repository.disconnectGoogleDrive();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.signedOut)),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final exportConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(dialogContext)!.deleteAccount),
        content: Text(AppLocalizations.of(dialogContext)!.deleteAccountExportWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(dialogContext)!.deleteAccountContinue),
          ),
        ],
      ),
    );
    if (exportConfirmed != true || !mounted) return;

    final wordConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text(AppLocalizations.of(dialogContext)!.deleteAccount),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppLocalizations.of(dialogContext)!.deleteAccountTypeToConfirm),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(dialogContext)!.deleteAccountConfirmWord,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppLocalizations.of(dialogContext)!.cancel),
            ),
            FilledButton(
              onPressed: () {
                final confirmed = controller.text.trim().toLowerCase() == 'eliminar';
                Navigator.pop(dialogContext, confirmed);
              },
              child: Text(AppLocalizations.of(dialogContext)!.delete),
            ),
          ],
        );
      },
    );
    if (wordConfirmed != true || !mounted) return;

    // Si Drive está conectado, preguntar si borrar también la copia de appDataFolder
    final deleteDrive = repository.driveAccount != null;
    bool deleteDriveCopy = false;
    if (deleteDrive) {
      deleteDriveCopy = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppLocalizations.of(dialogContext)!.deleteAccountDrive),
          content: Text(AppLocalizations.of(dialogContext)!.deleteAccountDriveWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppLocalizations.of(dialogContext)!.deleteAccountKeepDriveCopy),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(AppLocalizations.of(dialogContext)!.delete),
            ),
          ],
        ),
      ) ?? false;
    }

    try {
      final driveError = await repository.deleteAllData(
        deleteDriveCopy: deleteDriveCopy,
      );
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              driveError == null ? l10n.accountDeleted : l10n.deleteAccountDriveError,
            ),
          ),
        );
        context.go('/library');
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.deleteAccountError}: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = repository.profile;
    final driveAccount = repository.driveAccount;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAccount)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tarjeta de foto
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: profile.avatarPath != null
                    ? FileImage(File(profile.avatarPath!))
                    : null,
                child: profile.avatarPath == null
                    ? const Icon(Icons.person_rounded)
                    : null,
              ),
              title: Text(profile.displayName),
              subtitle: Text('@${profile.username}'),
              trailing: _isPickingAvatar
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_camera_rounded),
              onTap: _selectAvatar,
            ),
          ),
          const SizedBox(height: 24),

          // NAME
          Text(l10n.settingsAccountName, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.settingsAccountNameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // USERNAME
          Text(l10n.settingsAccountUsername, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: l10n.settingsAccountUsernameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // BIOGRAPHY
          Text(l10n.settingsAccountBio, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _bioController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.settingsAccountBioLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),

          // ACCOUNT INFORMATION
          Text(l10n.settingsAccountInfo, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.email_rounded),
              title: Text(l10n.settingsAccountEmail),
              subtitle: Text(driveAccount?.email ?? l10n.settingsAccountEmailNotConnected),
              trailing: driveAccount != null
                  ? const Icon(Icons.verified_rounded, color: Colors.green)
                  : null,
            ),
          ),
          const SizedBox(height: 24),

          // Drive
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(repository.syncState.label),
                  subtitle: Text(
                    repository.syncError ??
                        (driveAccount == null
                            ? l10n.driveNotConnected
                            : l10n.driveAccount(driveAccount!.email)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: repository.syncState == SyncConnectionState.syncing
                              ? null
                              : () => repository.syncWithDrive(),
                          icon: const Icon(Icons.sync_rounded),
                          label: Text(l10n.sync),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: driveAccount == null
                            ? null
                            : _disconnectDrive,
                        child: Text(l10n.disconnect),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sign out
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: Text(l10n.signOut),
              subtitle: Text(l10n.signOutDescription),
              onTap: _signOut,
            ),
          ),
          const SizedBox(height: 24),

          // Delete account
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
              title: Text(l10n.deleteAccount, style: const TextStyle(color: Colors.red)),
              onTap: _deleteAccount,
            ),
          ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}
