import 'package:flutter/material.dart';

import '../../../data/services/home_widget_service.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

/// Ajustes y guía de los widgets de la pantalla de inicio (solo Android).
class HomeWidgetsSettingsScreen extends StatefulWidget {
  const HomeWidgetsSettingsScreen({super.key});

  @override
  State<HomeWidgetsSettingsScreen> createState() =>
      _HomeWidgetsSettingsScreenState();
}

class _HomeWidgetsSettingsScreenState extends State<HomeWidgetsSettingsScreen> {
  double _opacity = 0.92;
  String _theme = 'system';
  int _cornerRadius = 20;
  bool _discreet = false;
  bool _compact = false;
  String _shelfStyle = 'covers';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await HomeWidgetService.loadPrefs();
    if (!mounted) return;
    setState(() {
      _opacity = (prefs['opacity'] as num?)?.toDouble().clamp(0.2, 1.0) ?? 0.92;
      _theme = (prefs['theme'] as String?) ?? 'system';
      _cornerRadius = (prefs['cornerRadius'] as num?)?.toInt().clamp(8, 32) ?? 20;
      _discreet = prefs['discreet'] == true;
      _compact = prefs['compact'] == true;
      _shelfStyle = (prefs['shelfStyle'] as String?) ?? 'covers';
      _loaded = true;
    });
  }

  Future<void> _save() async {
    await HomeWidgetService.savePrefs({
      'opacity': _opacity,
      'theme': _theme,
      'cornerRadius': _cornerRadius,
      'discreet': _discreet,
      'compact': _compact,
      'shelfStyle': _shelfStyle,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final widgets = [
      (Icons.shelves, l10n.widgetShelfName, l10n.widgetShelfHelp),
      (Icons.format_quote_rounded, l10n.quoteOfTheDayTitle, l10n.widgetQuoteHelp),
      (Icons.timer_outlined, l10n.widgetTimerName, l10n.widgetTimerHelp),
      (Icons.menu_book_outlined, l10n.widgetProgressName, l10n.widgetProgressHelp),
      (Icons.flag_outlined, l10n.widgetGoalName, l10n.widgetGoalHelp),
      (Icons.local_fire_department_outlined, l10n.widgetStreakName, l10n.widgetStreakHelp),
      (Icons.calendar_month_outlined, l10n.widgetCalendarName, l10n.widgetCalendarHelp),
    ];
    return SettingsPage(
      title: l10n.settingsHomeWidgets,
      children: [
        if (_loaded) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Apariencia y acciones',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          await HomeWidgetService.refresh();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Widgets actualizados'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Actualizar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Opacidad: ${(_opacity * 100).round()}%'),
                  Slider(
                    value: _opacity,
                    min: 0.2,
                    max: 1.0,
                    divisions: 16,
                    onChanged: (v) => setState(() => _opacity = v),
                    onChangeEnd: (_) => _save(),
                  ),
                  Text('Radio de esquinas: $_cornerRadius dp'),
                  Slider(
                    value: _cornerRadius.toDouble(),
                    min: 8,
                    max: 32,
                    divisions: 12,
                    onChanged: (v) => setState(() => _cornerRadius = v.round()),
                    onChangeEnd: (_) => _save(),
                  ),
                  const SizedBox(height: 4),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'system', label: Text('Sistema')),
                      ButtonSegment(value: 'dark', label: Text('Oscuro')),
                      ButtonSegment(value: 'light', label: Text('Claro')),
                    ],
                    selected: {_theme},
                    onSelectionChanged: (sel) {
                      setState(() => _theme = sel.first);
                      _save();
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Estantería',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'covers', label: Text('Portadas')),
                      ButtonSegment(value: 'spines', label: Text('Lomos')),
                    ],
                    selected: {_shelfStyle},
                    onSelectionChanged: (sel) {
                      setState(() => _shelfStyle = sel.first);
                      _save();
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Modo discreto'),
                    subtitle: const Text(
                      'Oculta citas y títulos en la pantalla de inicio',
                    ),
                    value: _discreet,
                    onChanged: (v) {
                      setState(() => _discreet = v);
                      _save();
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Densidad compacta'),
                    subtitle: const Text(
                      'Texto más ajustado para widgets pequeños',
                    ),
                    value: _compact,
                    onChanged: (v) {
                      setState(() => _compact = v);
                      _save();
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.timer_outlined),
                    title: const Text('Cambiar libro del temporizador'),
                    subtitle: const Text(
                      'Reabre el selector de libro para el widget activo',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final opened = await HomeWidgetService.openTimerPicker();
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Añade primero el widget de temporizador en tu pantalla de inicio',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(l10n.widgetAddInstructions),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final (icon, name, help) in widgets)
                ListTile(
                  leading: Icon(icon),
                  title: Text(name),
                  subtitle: Text(help),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
