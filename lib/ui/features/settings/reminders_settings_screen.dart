import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/reading_reminder_service.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

/// Los recordatorios solo se programan en Android.
bool get settingsRemindersSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

const MethodChannel _appSettingsChannel = MethodChannel('readlog/app_settings');

/// Abre los ajustes de optimización de batería de Android.
/// Devuelve false si no se pudo abrir (plataforma distinta o canal ausente).
Future<bool> openBatteryOptimizationSettings() async {
  if (kIsWeb || !Platform.isAndroid) return false;
  try {
    return await _appSettingsChannel.invokeMethod<bool>(
          'openBatteryOptimization',
        ) ??
        false;
  } catch (_) {
    return false;
  }
}

/// Aviso de optimización de batería (G1). Se muestra al activar recordatorios.
Future<void> showBatteryOptimizationNotice(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.reminderBatteryTitle),
      content: Text(dialogContext.l10n.reminderBatteryMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(dialogContext.l10n.reminderBatteryDismiss),
        ),
        FilledButton(
          onPressed: () async {
            await openBatteryOptimizationSettings();
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
            }
          },
          child: Text(dialogContext.l10n.reminderBatteryOpenSettings),
        ),
      ],
    ),
  );
}

class RemindersSettingsScreen extends StatelessWidget {
  const RemindersSettingsScreen({
    super.key,
    required this.repository,
    this.reminderScheduler,
  });

  final ReadlogRepository repository;
  final ReadingReminderScheduler? reminderScheduler;

  ReadingReminderScheduler get _scheduler =>
      reminderScheduler ?? ReadingReminderService.instance;

  Future<void> _toggleReminders(BuildContext context, bool enabled) async {
    final settings = repository.settings;
    if (enabled) {
      final granted = await _scheduler.requestPermission();
      if (!context.mounted) return;
      if (!granted) {
        showSettingsMessage(context, context.l10n.readingReminderPermissionDenied);
        return;
      }
    }
    await repository.updateSettings(
      settings.copyWith(remindersEnabled: enabled),
    );
    if (enabled && context.mounted) {
      await showBatteryOptimizationNotice(context);
    }
  }

  Future<void> _toggleReminderDay(int day) async {
    final settings = repository.settings;
    final days = settings.reminderDays.toSet();
    if (!days.remove(day)) days.add(day);
    await repository.updateSettings(
      settings.copyWith(reminderDays: days.toList()..sort()),
    );
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final settings = repository.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked == null) return;
    await repository.updateSettings(
      settings.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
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
          title: context.l10n.readingReminders,
          children: [
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    key: const ValueKey('reading-reminders-enabled'),
                    title: Text(context.l10n.readingReminders),
                    subtitle: Text(context.l10n.readingRemindersDescription),
                    value: settings.remindersEnabled,
                    onChanged: (value) => _toggleReminders(context, value),
                  ),
                  ListTile(
                    key: const ValueKey('reading-reminder-time'),
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(context.l10n.readingReminderTime),
                    trailing: Text(
                      TimeOfDay(
                        hour: settings.reminderHour,
                        minute: settings.reminderMinute,
                      ).format(context),
                    ),
                    onTap: () => _pickReminderTime(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final (day, label) in [
                          (DateTime.monday, context.l10n.monday),
                          (DateTime.tuesday, context.l10n.tuesday),
                          (DateTime.wednesday, context.l10n.wednesday),
                          (DateTime.thursday, context.l10n.thursday),
                          (DateTime.friday, context.l10n.friday),
                          (DateTime.saturday, context.l10n.saturday),
                          (DateTime.sunday, context.l10n.sunday),
                        ])
                          FilterChip(
                            key: ValueKey('reading-reminder-day-$day'),
                            label: Text(label),
                            selected: settings.reminderDays.contains(day),
                            onSelected: (_) => _toggleReminderDay(day),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
