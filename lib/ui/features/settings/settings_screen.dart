import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import '../profile/profile_screen.dart' show ProfileEditorDialog;
import 'settings_common.dart';
import 'settings_search_index.dart';

typedef AppVersionLoader = Future<String> Function();

Future<String> loadAppVersion() async =>
    (await PackageInfo.fromPlatform()).version;

/// Índice de Configuración: buscador, perfil, secciones y versión.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    this.appVersionLoader,
  });

  final ReadlogRepository repository;

  /// Permite sustituir la lectura de la versión en las pruebas.
  final AppVersionLoader? appVersionLoader;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ReadlogRepository get repository => widget.repository;

  String _searchQuery = '';
  late final Future<String?> _version = _readVersion();

  Future<String?> _readVersion() async {
    try {
      return await (widget.appVersionLoader ?? loadAppVersion)();
    } catch (_) {
      return null;
    }
  }

  void _editProfile(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ProfileEditorDialog(
        repository: repository,
        profile: repository.profile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final entries = buildSettingsEntries(context, repository);
        final rawQuery = _searchQuery.trim();
        final searching = rawQuery.isNotEmpty;
        return SettingsPage(
          title: context.l10n.configuration,
          children: [
            TextField(
              key: const ValueKey('settings-search'),
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                labelText: context.l10n.searchSettings,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: searching
                    ? IconButton(
                        tooltip: context.l10n.clearSearch,
                        onPressed: () => setState(() => _searchQuery = ''),
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            if (searching)
              ..._searchResults(context, entries, rawQuery)
            else ...[
              _ProfileCard(
                repository: repository,
                onTap: () => _editProfile(context),
              ),
              const SizedBox(height: 24),
              for (final section in SettingsSection.values)
                ..._section(context, section, entries),
            ],
            const SizedBox(height: 8),
            FutureBuilder<String?>(
              future: _version,
              builder: (context, snapshot) {
                final version = snapshot.data;
                if (version == null) return const SizedBox.shrink();
                return Center(
                  child: Text(
                    context.l10n.settingsVersion(version),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  List<Widget> _section(
    BuildContext context,
    SettingsSection section,
    List<SettingsEntry> entries,
  ) {
    final rows = entries
        .where((entry) => !entry.isNested && entry.section == section)
        .toList();
    if (rows.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          settingsSectionLabel(context, section).toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            letterSpacing: 0.8,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Card(
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) const Divider(height: 1),
              _SettingsRow(entry: row),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _searchResults(
    BuildContext context,
    List<SettingsEntry> entries,
    String query,
  ) {
    final matching = entries.where((entry) => entry.matches(query)).toList();
    final hits = [
      ...matching.where((entry) => !entry.isNested),
      ...matching.where((entry) => entry.isNested),
    ];
    if (hits.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(child: Text(context.l10n.settingsNoResults(query))),
        ),
      ];
    }
    return [
      Card(
        child: Column(
          children: [
            for (final (index, hit) in hits.indexed) ...[
              if (index > 0) const Divider(height: 1),
              _SettingsRow(entry: hit),
            ],
          ],
        ),
      ),
    ];
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.repository, required this.onTap});

  final ReadlogRepository repository;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final profile = repository.profile;
    final avatarPath = profile.avatarPath;
    final avatarFile =
        (!kIsWeb && avatarPath != null && File(avatarPath).existsSync())
        ? File(avatarPath)
        : null;
    return Card(
      child: ListTile(
        key: const ValueKey('settings-profile-card'),
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: avatarFile == null ? null : FileImage(avatarFile),
          child: avatarFile == null
              ? Text(
                  profile.displayName.isEmpty
                      ? 'R'
                      : profile.displayName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: Text(profile.displayName),
        subtitle: Text(profile.username),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.entry});

  final SettingsEntry entry;

  @override
  Widget build(BuildContext context) {
    final subtitle = entry.parentTitle ?? entry.subtitle;
    return ListTile(
      key: ValueKey('settings-row-${entry.id}'),
      leading: Icon(entry.icon),
      title: Text(entry.title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(entry.route),
    );
  }
}
