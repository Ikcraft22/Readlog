import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/reading_reminder_service.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'reminders_settings_screen.dart';

/// Pantalla de Notificaciones (J3).
/// Interruptor de recordatorios, días, hora, aviso de batería y resumen mensual.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.repository,
  });

  final ReadlogRepository repository;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  ReadlogRepository get repository => widget.repository;

  late bool _remindersEnabled;
  late List<int> _reminderDays;
  late int _reminderHour;
  late int _reminderMinute;
  late bool _monthlySummaryEnabled;

  @override
  void initState() {
    super.initState();
    final settings = repository.settings;
    _remindersEnabled = settings.remindersEnabled;
    _reminderDays = List.from(settings.reminderDays);
    _reminderHour = settings.reminderHour;
    _reminderMinute = settings.reminderMinute;
    _monthlySummaryEnabled = settings.monthlySummaryNotification;
  }

  Future<void> _save() async {
    await repository.updateSettings(
      repository.settings.copyWith(
        remindersEnabled: _remindersEnabled,
        reminderDays: _reminderDays,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        monthlySummaryNotification: _monthlySummaryEnabled,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.settingsSaved)),
      );
    }
  }

  Future<bool> _requestPermission() async {
    final granted = await ReadingReminderService.instance.requestPermission();
    if (!mounted) return granted;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.notificationsPermissionDenied)),
      );
    }
    return granted;
  }

  Future<void> _openBatterySettings() async {
    final abierto = await openBatteryOptimizationSettings();
    if (!abierto && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.batterySettingsError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = repository.settings;

    // En Windows, mostrar aviso
    if (!Platform.isAndroid) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.settingsNotifications)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline_rounded, size: 64),
                const SizedBox(height: 16),
                Text(
                  l10n.notificationsNotAvailable,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.notificationsAndroidOnly,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsNotifications)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Interruptor de recordatorios
          SwitchListTile(
            title: Text(l10n.settingsRemindersEnabled),
            subtitle: Text(l10n.settingsRemindersEnabledSubtitle),
            value: _remindersEnabled,
            onChanged: (value) async {
              if (!value) {
                setState(() => _remindersEnabled = false);
                await _save();
                return;
              }
              final granted = await _requestPermission();
              if (!granted) {
                setState(() => _remindersEnabled = false);
                return;
              }
              setState(() => _remindersEnabled = true);
              await _save();
              if (mounted) await showBatteryOptimizationNotice(context);
            },
          ),
          const Divider(height: 32),

          // Días
          Text(l10n.settingsReminderDays, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (index) {
              final day = index + 1;
              final enabled = _reminderDays.contains(day);
              final firstDayOfWeek = 1; // Lunes (se puede hacer configurable en J9)
              final dayIndex = (day - firstDayOfWeek + 7) % 7;
              final dayNames = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (enabled) {
                          _reminderDays.remove(day);
                        } else {
                          _reminderDays.add(day);
                        }
                      });
                      _save();
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: enabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: Text(
                          dayNames[dayIndex],
                          style: TextStyle(
                            color: enabled
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          // Hora
          Text(l10n.settingsReminderTime, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.access_time_rounded),
              title: Text(l10n.settingsReminderTime),
              subtitle: Text(
                '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
                );
                if (time != null && mounted) {
                  setState(() {
                    _reminderHour = time.hour;
                    _reminderMinute = time.minute;
                  });
                  await _save();
                }
              },
            ),
          ),
          const SizedBox(height: 24),

          // Aviso de batería
          ListTile(
            leading: const Icon(Icons.battery_alert_rounded),
            title: Text(l10n.settingsBatteryOptimization),
            subtitle: Text(l10n.settingsBatteryOptimizationSubtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: _openBatterySettings,
          ),
          const SizedBox(height: 24),

          // Resumen mensual
          SwitchListTile(
            title: Text(l10n.settingsMonthlySummary),
            subtitle: Text(l10n.settingsMonthlySummarySubtitle),
            value: _monthlySummaryEnabled,
            onChanged: (value) {
              setState(() => _monthlySummaryEnabled = value);
              _save();
            },
          ),
        ],
      ),
    );
  }
}
