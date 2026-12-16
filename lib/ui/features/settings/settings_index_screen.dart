import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Índice de Configuración (J1).
/// Pantalla raíz con buscador, tarjeta de perfil y las seis secciones.
class SettingsIndexScreen extends StatefulWidget {
  const SettingsIndexScreen({
    super.key,
    required this.repository,
  });

  final ReadlogRepository repository;

  @override
  State<SettingsIndexScreen> createState() => _SettingsIndexScreenState();
}

class _SettingsIndexScreenState extends State<SettingsIndexScreen> {
  ReadlogRepository get repository => widget.repository;

  String _searchQuery = '';
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _packageInfo = info);
    }
  }

  bool _matchesItem(String query, String title, String? subtitle,
      List<String> synonyms) {
    if (query.isEmpty) return true;
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
        (subtitle != null && subtitle.toLowerCase().contains(lowerQuery)) ||
        synonyms.any((s) => s.toLowerCase().contains(lowerQuery));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _searchQuery.trim().toLowerCase();
    final profile = repository.profile;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.configuration)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Buscador
          TextField(
            key: const ValueKey('settings-search'),
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              labelText: l10n.searchSettings,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearSearch,
                      onPressed: () => setState(() => _searchQuery = ''),
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Tarjeta de perfil
          if (_matchesItem(query, l10n.editProfile, profile.username, []))
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: profile.avatarPath != null
                      ? FileImageCompat(profile.avatarPath!)
                      : null,
                  child: profile.avatarPath == null
                      ? const Icon(Icons.person_rounded)
                      : null,
                ),
                title: Text(profile.displayName),
                subtitle: Text(profile.username),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  GoRouter.of(context).push('/settings/account');
                },
              ),
            ),
          const SizedBox(height: 24),

          // Secciones
          // Por ahora, mientras J2-J16 no estén implementadas, solo mostramos
          // CUENTA que navega a J2.
          _buildSection(
            query,
            l10n.settingsSectionAccount,
            Icons.account_circle_rounded,
            [
              _buildSettingItem(
                query,
                l10n.settingsAccount,
                l10n.settingsAccountSubtitle,
                Icons.person_rounded,
                ['cuenta', 'perfil', 'editar'],
                () => GoRouter.of(context).push('/settings/account'),
              ),
            ],
          ),
          _buildSection(
            query,
            l10n.configuration,
            Icons.settings_rounded,
            [
              _buildSettingItem(
                query,
                l10n.configuration,
                l10n.settingsLegacySubtitle,
                Icons.settings_rounded,
                ['ajustes', 'configuración', 'antiguo'],
                () => GoRouter.of(context).push('/settings/legacy'),
              ),
            ],
          ),

          // Versión al pie
          if (_packageInfo != null)
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 16),
              child: Center(
                child: Text(
                  'Readlog v${_packageInfo!.version}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String query,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    final hasVisibleChildren = children.any((child) => child is! SizedBox);
    if (!hasVisibleChildren) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(children: children),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSettingItem(
    String query,
    String title,
    String? subtitle,
    IconData icon,
    List<String> synonyms,
    VoidCallback onTap,
  ) {
    if (!_matchesItem(query, title, subtitle, synonyms)) {
      return const SizedBox.shrink();
    }
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

/// Compatibilidad para usar rutas de archivo con CircleAvatar backgroundImage.
class FileImageCompat extends ImageProvider<Object> {
  final String path;

  const FileImageCompat(this.path);

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) async => path;

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) {
    // Implementación mínima: en producción se usaría file_image
    throw UnimplementedError('FileImageCompat needs full implementation');
  }
}
