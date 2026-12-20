import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import 'settings_common.dart';

class ReadingSpeedSettingsScreen extends StatefulWidget {
  const ReadingSpeedSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ReadingSpeedSettingsScreen> createState() =>
      _ReadingSpeedSettingsScreenState();
}

class _ReadingSpeedSettingsScreenState
    extends State<ReadingSpeedSettingsScreen> {
  ReadlogRepository get repository => widget.repository;

  int? _readingSpeedDraft;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final settings = repository.settings;
        final speed = _readingSpeedDraft ?? settings.readingSpeedPagesPerHour;
        return SettingsPage(
          title: context.l10n.readingSpeed,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.pagesPerHour('$speed'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Column(
                      children: [
                        for (final preset
                            in ReadlogCatalogs.readingSpeedPresets)
                          Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              key: ValueKey(
                                'reading-speed-${preset.pagesPerHour}',
                              ),
                              selected: speed == preset.pagesPerHour,
                              title: Text(preset.label),
                              subtitle: Text(
                                context.l10n.pagesPerHour(
                                  '${preset.pagesPerHour}',
                                ),
                              ),
                              trailing: speed == preset.pagesPerHour
                                  ? const Icon(Icons.check_circle_rounded)
                                  : null,
                              onTap: () async {
                                await repository.updateSettings(
                                  settings.copyWith(
                                    readingSpeedPagesPerHour:
                                        preset.pagesPerHour,
                                  ),
                                );
                                if (mounted) {
                                  setState(() => _readingSpeedDraft = null);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(context.l10n.readingSpeedAdjustment),
                    Slider(
                      key: const ValueKey('reading-speed-slider'),
                      min: 10,
                      max: 120,
                      divisions: 110,
                      value: speed.clamp(10, 120).toDouble(),
                      label: '$speed',
                      onChanged: (value) => setState(
                        () => _readingSpeedDraft = value.round(),
                      ),
                      onChangeEnd: (value) async {
                        await repository.updateSettings(
                          settings.copyWith(
                            readingSpeedPagesPerHour: value.round(),
                          ),
                        );
                        if (mounted) {
                          setState(() => _readingSpeedDraft = null);
                        }
                      },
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
