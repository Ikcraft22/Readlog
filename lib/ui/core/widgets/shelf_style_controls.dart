import 'package:flutter/material.dart';

import '../../../core/constants/catalogs.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';

/// Selectores compartidos para madera, iluminación y fondo de pared de estantería.
class ShelfStyleControls extends StatelessWidget {
  const ShelfStyleControls({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lightingOptions = <(String, String)>[
      ('none', l10n.shelfLightingNone),
      ('warm', l10n.shelfLightingWarm),
      ('cool', l10n.shelfLightingCool),
      ('spotlight', l10n.shelfLightingSpotlight),
    ];
    final wallOptions = <(String, String)>[
      ('none', l10n.shelfWallNone),
      ('plaster', l10n.shelfWallPlaster),
      ('wood_panel', l10n.shelfWallWoodPanel),
      ('brick', l10n.shelfWallBrick),
      ('library_dark', l10n.shelfWallClassic),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.shelfWoodLabel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final preset in ReadlogCatalogs.shelfWoodPresets)
              ChoiceChip(
                key: ValueKey('shelf-wood-${preset.id}'),
                avatar: preset.id == 'per_shelf'
                    ? const Icon(Icons.tune_rounded, size: 16)
                    : CircleAvatar(
                        radius: 8,
                        backgroundColor: Color(preset.colorHex),
                      ),
                label: Text(preset.label),
                selected: settings.shelfWoodStyle == preset.id,
                onSelected: (_) => onChanged(
                  settings.copyWith(shelfWoodStyle: preset.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.shelfLightingLabel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (id, label) in lightingOptions)
              ChoiceChip(
                key: ValueKey('shelf-lighting-$id'),
                label: Text(label),
                selected: settings.shelfLighting == id,
                onSelected: (_) => onChanged(
                  settings.copyWith(shelfLighting: id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.shelfWallLabel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (id, label) in wallOptions)
              ChoiceChip(
                key: ValueKey('shelf-wall-$id'),
                label: Text(label),
                selected: settings.shelfWallStyle == id,
                onSelected: (_) => onChanged(
                  settings.copyWith(shelfWallStyle: id),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
