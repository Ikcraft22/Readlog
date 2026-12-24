import 'package:flutter/material.dart';

import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
import 'shelf_style_controls.dart';

/// Todos los ajustes de «Estantería y visualización»: modo de vista,
/// disposición, tamaño, espaciado, madera/luz/pared, indicadores y elementos
/// visuales. Lo comparten la pantalla de Configuración y la hoja de la
/// Biblioteca.
class ShelfDisplayControls extends StatelessWidget {
  const ShelfDisplayControls({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.displayMode,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final m in ShelfViewMode.values)
              ChoiceChip(
                key: ValueKey('shelf-view-${m.code}'),
                label: Text(m.label),
                selected: s.viewMode == m,
                onSelected: (_) => onChanged(s.copyWith(viewMode: m)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.layout, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final l in ShelfLayoutMode.values)
              ChoiceChip(
                key: ValueKey('shelf-layout-${l.code}'),
                label: Text(l.label),
                selected: s.layoutMode == l,
                onSelected: (_) => onChanged(s.copyWith(layoutMode: l)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.bookHeight,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final h in BookHeightSize.values)
              ChoiceChip(
                key: ValueKey('shelf-height-${h.code}'),
                label: Text(h.label),
                selected: s.bookHeight == h,
                onSelected: (_) => onChanged(s.copyWith(bookHeight: h)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.spacing, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final sp in ShelfSpacing.values)
              ChoiceChip(
                key: ValueKey('shelf-spacing-${sp.code}'),
                label: Text(sp.label),
                selected: s.shelfSpacing == sp,
                onSelected: (_) => onChanged(s.copyWith(shelfSpacing: sp)),
              ),
          ],
        ),
        const Divider(height: 24),
        ShelfStyleControls(settings: s, onChanged: onChanged),
        const Divider(height: 24),
        Text(
          l10n.progressAndRatingIndicators,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-progress-reading'),
          title: Text(l10n.progressInReadingBooks),
          value: s.showProgressReading,
          onChanged: (v) => onChanged(s.copyWith(showProgressReading: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-progress-to-read'),
          title: Text(l10n.progressInToReadBooks),
          value: s.showProgressToRead,
          onChanged: (v) => onChanged(s.copyWith(showProgressToRead: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-rating-finished'),
          title: Text(l10n.ratingInFinishedBooks),
          value: s.showRatingFinished,
          onChanged: (v) => onChanged(s.copyWith(showRatingFinished: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-progress-abandoned'),
          title: Text(l10n.progressInAbandonedBooks),
          value: s.showProgressAbandoned,
          onChanged: (v) => onChanged(s.copyWith(showProgressAbandoned: v)),
        ),
        const Divider(height: 20),
        Text(
          l10n.visualElements,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-book-count'),
          title: Text(l10n.bookCountPerShelf),
          value: s.showShelfBookCount,
          onChanged: (v) => onChanged(s.copyWith(showShelfBookCount: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-goal-badges'),
          title: Text(l10n.goalBadges),
          value: s.showGoalBadges,
          onChanged: (v) => onChanged(s.copyWith(showGoalBadges: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-favorite-badges'),
          title: Text(l10n.favoriteBadges),
          value: s.showFavoriteBadges,
          onChanged: (v) => onChanged(s.copyWith(showFavoriteBadges: v)),
        ),
        SwitchListTile(
          key: const ValueKey('shelf-show-shelf-colors'),
          title: Text(l10n.shelfColors),
          value: s.showShelfColors,
          onChanged: (v) => onChanged(s.copyWith(showShelfColors: v)),
        ),
      ],
    );
  }
}
