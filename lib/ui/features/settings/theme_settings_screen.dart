import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/background_catalog.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/theme/readlog_theme.dart';
import 'settings_common.dart';

/// «Tema y colores»: pestañas Temas y Fondo.
class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({
    super.key,
    required this.repository,
    this.initialTab = 0,
  });

  final ReadlogRepository repository;

  /// 0 = Temas, 1 = Fondo.
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab.clamp(0, 1),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.themeAndColors),
          bottom: TabBar(
            tabs: [
              Tab(key: const ValueKey('tab-themes'), text: l10n.themesTab),
              Tab(
                key: const ValueKey('tab-background'),
                text: l10n.backgroundTab,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ThemesTab(repository: repository),
            _BackgroundTab(repository: repository),
          ],
        ),
      ),
    );
  }
}

/// Lista centrada con el ancho máximo de Configuración.
class _TabScroll extends StatelessWidget {
  const _TabScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kSettingsMaxWidth),
      child: ListView(padding: const EdgeInsets.all(16), children: children),
    ),
  );
}

ThemePresetInfo _infoForLegacyCustom(AppSettings settings) => ThemePresetInfo(
  id: 'custom',
  isDark: settings.isDarkMode,
  background: Color(settings.customColors[0]),
  surface: Color(settings.customColors[1]),
  accent: Color(settings.customColors[2]),
  onSurface: Color(settings.customColors[3]),
);

class _ThemesTab extends StatelessWidget {
  const _ThemesTab({required this.repository});

  final ReadlogRepository repository;

  Future<void> _select(String id) => repository.updateSettings(
    repository.settings.copyWith(themePreset: id),
  );

  Future<void> _edit(BuildContext context, CustomTheme? existing) async {
    final id = existing?.id ?? repository.settings.nextCustomThemeId();
    if (id.isEmpty) return;
    final result = await showDialog<CustomTheme>(
      context: context,
      builder: (_) => _CustomThemeDialog(
        initial:
            existing ??
            CustomTheme(
              id: id,
              colors: List.of(AppSettings.defaultCustomColors),
              isDark: true,
            ),
      ),
    );
    if (result == null) return;
    final settings = repository.settings;
    final themes = [...settings.customThemes];
    final index = themes.indexWhere((theme) => theme.id == result.id);
    if (index >= 0) {
      themes[index] = result;
    } else {
      themes.add(result);
    }
    await repository.updateSettings(
      settings.copyWith(customThemes: themes, themePreset: result.id),
    );
  }

  Future<void> _delete(BuildContext context, CustomTheme theme) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteCustomTheme),
        content: Text(l10n.deleteCustomThemeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('theme-delete-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final settings = repository.settings;
    await repository.updateSettings(
      settings.copyWith(
        customThemes: [
          for (final item in settings.customThemes)
            if (item.id != theme.id) item,
        ],
        themePreset: settings.themePreset == theme.id
            ? 'midnight'
            : settings.themePreset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final l10n = context.l10n;
        final canCreate =
            settings.customThemes.length < AppSettings.maxCustomThemes;
        return _TabScroll(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final preset in ReadlogTheme.presets)
                  _ThemeCard(
                    key: ValueKey('theme-card-${preset.id}'),
                    name: context.localizedThemePresetName(preset.id),
                    info: preset,
                    selected: settings.themePreset == preset.id,
                    onTap: () => _select(preset.id),
                  ),
                if (settings.themePreset == 'custom' &&
                    settings.customColors.length >= 4)
                  _ThemeCard(
                    key: const ValueKey('theme-card-custom'),
                    name: l10n.themeCustom,
                    info: _infoForLegacyCustom(settings),
                    selected: true,
                    onTap: () {},
                  ),
                for (final theme in settings.customThemes)
                  _ThemeCard(
                    key: ValueKey('theme-card-${theme.id}'),
                    name: l10n.customThemeName(theme.number),
                    info: ReadlogTheme.infoForCustom(theme),
                    selected: settings.themePreset == theme.id,
                    onTap: () => _select(theme.id),
                    idKey: theme.id,
                    onEdit: () => _edit(context, theme),
                    onDelete: () => _delete(context, theme),
                  ),
                if (canCreate)
                  SizedBox(
                    width: _kThemeCardWidth,
                    child: OutlinedButton.icon(
                      key: const ValueKey('theme-create'),
                      onPressed: () => _edit(context, null),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.createCustomTheme),
                    ),
                  ),
              ],
            ),
            if (!canCreate) ...[
              const SizedBox(height: 12),
              Text(
                l10n.customThemeLimit,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        );
      },
    );
  }
}

const double _kThemeCardWidth = 150;

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    super.key,
    required this.name,
    required this.info,
    required this.selected,
    required this.onTap,
    this.idKey,
    this.onEdit,
    this.onDelete,
  });

  final String name;
  final String? idKey;
  final ThemePresetInfo info;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: _kThemeCardWidth,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: info.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? primary
                  : info.onSurface.withValues(alpha: 0.15),
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: info.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final color in [
                      info.background,
                      info.surface,
                      info.accent,
                      info.onSurface,
                    ])
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: info.onSurface.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: info.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_circle, size: 16, color: info.accent),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      info.isDark ? l10n.themeDark : l10n.themeLight,
                      style: TextStyle(
                        color: info.onSurface.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (onEdit != null)
                    _SmallIconButton(
                      key: ValueKey('theme-edit-$idKey'),
                      tooltip: l10n.editCustomTheme,
                      icon: Icons.edit_outlined,
                      color: info.onSurface,
                      onPressed: onEdit!,
                    ),
                  if (onDelete != null)
                    _SmallIconButton(
                      key: ValueKey('theme-delete-$idKey'),
                      tooltip: l10n.deleteCustomTheme,
                      icon: Icons.delete_outline,
                      color: info.onSurface,
                      onPressed: onDelete!,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallIconButton extends StatelessWidget {
  const _SmallIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    iconSize: 18,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
    color: color,
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

/// Editor de un tema propio: cuatro colores con vista previa.
class _CustomThemeDialog extends StatefulWidget {
  const _CustomThemeDialog({required this.initial});

  final CustomTheme initial;

  @override
  State<_CustomThemeDialog> createState() => _CustomThemeDialogState();
}

class _CustomThemeDialogState extends State<_CustomThemeDialog> {
  late final List<int> _colors = List.of(widget.initial.colors);

  Future<void> _pick(int index, String label) async {
    final color = await showDialog<int>(
      context: context,
      builder: (_) =>
          _ThemeColorPickerDialog(title: label, initialColor: _colors[index]),
    );
    if (color != null && mounted) setState(() => _colors[index] = color);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.themeBackgroundColor,
      l10n.themeSurfaceColor,
      l10n.themeAccentColor,
      l10n.themeTextColor,
    ];
    final isDark = Color(_colors[0]).computeLuminance() < 0.5;
    return AlertDialog(
      title: Text(l10n.customThemeName(widget.initial.number)),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color(_colors[0]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Color(_colors[1]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isDark ? l10n.themeDark : l10n.themeLight,
                    style: TextStyle(
                      color: Color(_colors[3]),
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: Color(_colors[2]),
                    ),
                  ),
                ),
              ),
              for (final (index, label) in labels.indexed)
                ListTile(
                  key: ValueKey('theme-color-$index'),
                  title: Text(label),
                  trailing: CircleAvatar(backgroundColor: Color(_colors[index])),
                  onTap: () => _pick(index, label),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('theme-save'),
          onPressed: () => Navigator.pop(
            context,
            widget.initial.copyWith(colors: _colors, isDark: isDark),
          ),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _BackgroundTab extends StatelessWidget {
  const _BackgroundTab({required this.repository});

  final ReadlogRepository repository;

  Future<void> _select(String id) => repository.updateSettings(
    repository.settings.copyWith(backgroundPattern: id),
  );

  Future<void> _pickPhoto(BuildContext context) async {
    final l10n = context.l10n;
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final path = await repository.coverService.persistBackgroundPhoto(
        bytes,
        extension: file.extension == null ? '.img' : '.${file.extension}',
      );
      await repository.updateSettings(
        repository.settings.copyWith(
          backgroundPhotoPath: path,
          backgroundPattern: BackgroundCatalog.photoId,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      showSettingsMessage(context, l10n.backgroundPhotoError('$error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final l10n = context.l10n;
        final hasPhoto =
            settings.backgroundPhotoPath.isNotEmpty &&
            File(settings.backgroundPhotoPath).existsSync();
        return _TabScroll(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final id in BackgroundCatalog.painterIds)
                  _BackgroundTile(
                    key: ValueKey('background-$id'),
                    label: context.localizedBackgroundName(id),
                    selected: settings.backgroundPattern == id,
                    onTap: () => _select(id),
                    preview: _PainterPreview(id: id),
                  ),
                for (final id in BackgroundCatalog.imageIds)
                  _BackgroundTile(
                    key: ValueKey('background-$id'),
                    label: context.localizedBackgroundName(id),
                    selected: settings.backgroundPattern == id,
                    onTap: () => _select(id),
                    preview: Image.asset(
                      BackgroundCatalog.assetFor(id)!,
                      fit: BoxFit.cover,
                      cacheWidth: 240,
                    ),
                  ),
                _BackgroundTile(
                  key: const ValueKey('background-photo'),
                  label: l10n.backgroundYourPhoto,
                  selected: settings.backgroundPattern ==
                      BackgroundCatalog.photoId,
                  onTap: () =>
                      hasPhoto ? _select(BackgroundCatalog.photoId) : _pickPhoto(context),
                  preview: hasPhoto
                      ? Image.file(
                          File(settings.backgroundPhotoPath),
                          fit: BoxFit.cover,
                          cacheWidth: 240,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        )
                      : const Icon(Icons.add_photo_alternate_outlined, size: 36),
                ),
              ],
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('background-change-photo'),
                  onPressed: () => _pickPhoto(context),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.backgroundChangePhoto),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

const double _kBackgroundTileWidth = 100;

class _PainterPreview extends StatelessWidget {
  const _PainterPreview({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Center(
    child: Icon(switch (id) {
      'dots' => Icons.grain,
      'lines' => Icons.view_headline,
      'paper' => Icons.description_outlined,
      _ => Icons.block,
    }, size: 32),
  );
}

class _BackgroundTile extends StatelessWidget {
  const _BackgroundTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.preview,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: _kBackgroundTileWidth,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: _kBackgroundTileWidth,
              height: _kBackgroundTileWidth,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              child: preview,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeColorPickerDialog extends StatefulWidget {
  const _ThemeColorPickerDialog({
    required this.title,
    required this.initialColor,
  });

  final String title;
  final int initialColor;

  @override
  State<_ThemeColorPickerDialog> createState() =>
      _ThemeColorPickerDialogState();
}

class _ThemeColorPickerDialogState extends State<_ThemeColorPickerDialog> {
  late final TextEditingController _controller;
  String? _inputError;

  static const _palette = [
    0xFF0E1117,
    0xFF171C26,
    0xFFF8F4EC,
    0xFFFFFFFF,
    0xFF2B241E,
    0xFFE6EAF2,
    0xFF6C8EF5,
    0xFFF4A261,
    0xFF52B788,
    0xFFB388EB,
    0xFFE76F51,
    0xFF4ECDC4,
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialColor.toRadixString(16).padLeft(8, '0').substring(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveColor() {
    final value = _controller.text.trim();
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(value)) {
      setState(() => _inputError = context.l10n.invalidHexColor);
      return;
    }
    final parsed = int.parse(value, radix: 16);
    Navigator.pop(context, value.length == 6 ? 0xFF000000 | parsed : parsed);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: context.l10n.hexColor,
              prefixText: '#',
              errorText: _inputError,
            ),
            maxLength: 8,
          ),
          SizedBox(
            height: 168,
            child: GridView.count(
              crossAxisCount: 4,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final color in _palette)
                  IconButton(
                    tooltip: '#${color.toRadixString(16).toUpperCase()}',
                    onPressed: () => Navigator.pop(context, color),
                    icon: Icon(Icons.circle, color: Color(color)),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _saveColor, child: Text(context.l10n.apply)),
    ],
  );
}
