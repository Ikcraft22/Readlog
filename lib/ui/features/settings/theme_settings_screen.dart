import 'package:flutter/material.dart';

import '../../../domain/models/goal_and_profile.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/theme/readlog_theme.dart';
import 'settings_common.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  Future<void> _editThemeColor(
    BuildContext context,
    AppSettings settings,
    int colorIndex,
  ) async {
    final colorLabels = [
      context.l10n.themeBackgroundColor,
      context.l10n.themeSurfaceColor,
      context.l10n.themeAccentColor,
      context.l10n.themeTextColor,
    ];
    final colors = settings.customColors.length == 4
        ? settings.customColors
        : const [0xFF0E1117, 0xFF171C26, 0xFF6C8EF5, 0xFFE6EAF2];
    final selectedColor = await showDialog<int>(
      context: context,
      builder: (_) => _ThemeColorPickerDialog(
        title: colorLabels[colorIndex],
        initialColor: colors[colorIndex],
      ),
    );
    if (selectedColor == null || !context.mounted) return;

    final updatedColors = List<int>.of(colors)..[colorIndex] = selectedColor;
    await repository.updateSettings(
      settings.copyWith(
        themePreset: 'custom',
        customColors: updatedColors,
        isDarkMode: colorIndex == 0
            ? Color(selectedColor).computeLuminance() < 0.5
            : settings.isDarkMode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        return SettingsPage(
          title: context.l10n.theme,
          children: [
            Card(
              child: RadioGroup<String>(
                groupValue: settings.themePreset,
                onChanged: (value) {
                  if (value != null) {
                    repository.updateSettings(
                      settings.copyWith(themePreset: value),
                    );
                  }
                },
                child: Column(
                  children: [
                    for (final preset in ReadlogTheme.presets)
                      RadioListTile<String>(
                        title: Text(
                          context.localizedThemePresetName(preset.id),
                        ),
                        value: preset.id,
                      ),
                    RadioListTile<String>(
                      title: Text(context.l10n.customTheme),
                      value: 'custom',
                    ),
                    for (final (index, label) in [
                      context.l10n.themeBackgroundColor,
                      context.l10n.themeSurfaceColor,
                      context.l10n.themeAccentColor,
                      context.l10n.themeTextColor,
                    ].indexed)
                      ListTile(
                        key: ValueKey('theme-color-$index'),
                        title: Text(label),
                        trailing: CircleAvatar(
                          backgroundColor: Color(
                            settings.customColors.length == 4
                                ? settings.customColors[index]
                                : const [
                                    0xFF0E1117,
                                    0xFF171C26,
                                    0xFF6C8EF5,
                                    0xFFE6EAF2,
                                  ][index],
                          ),
                        ),
                        onTap: () => _editThemeColor(context, settings, index),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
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
