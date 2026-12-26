import 'package:flutter/material.dart';

import '../../../domain/use_cases/color_group.dart';
import '../../../l10n/context_localizations.dart';

/// Fila de bolitas para filtrar la biblioteca por familia de color.
class ColorFilterBar extends StatelessWidget {
  const ColorFilterBar({
    super.key,
    required this.groups,
    required this.selected,
    required this.onToggle,
  });

  final List<ColorGroup> groups;
  final Set<ColorGroup> selected;
  final ValueChanged<ColorGroup> onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final group in groups)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Tooltip(
                message: _label(context, group),
                child: InkResponse(
                  key: ValueKey('library-color-${group.name}'),
                  onTap: () => onToggle(group),
                  radius: 20,
                  child: Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _swatch(group),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected.contains(group)
                              ? scheme.primary
                              : scheme.onSurface.withValues(alpha: 0.25),
                          width: selected.contains(group) ? 3 : 1,
                        ),
                      ),
                      child: selected.contains(group)
                          ? Icon(
                              Icons.check,
                              size: 14,
                              color:
                                  group == ColorGroup.light ||
                                      group == ColorGroup.yellow
                                  ? Colors.black
                                  : Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Color _swatch(ColorGroup group) => switch (group) {
  ColorGroup.red => const Color(0xFFD64545),
  ColorGroup.orange => const Color(0xFFE8833A),
  ColorGroup.yellow => const Color(0xFFF2C94C),
  ColorGroup.green => const Color(0xFF4C9A6A),
  ColorGroup.blue => const Color(0xFF4A7FC1),
  ColorGroup.purple => const Color(0xFF8264B8),
  ColorGroup.pink => const Color(0xFFD96C9F),
  ColorGroup.light => const Color(0xFFF5EFE3),
  ColorGroup.dark => const Color(0xFF111111),
  ColorGroup.gray => const Color(0xFF8A8A8A),
};

String _label(BuildContext context, ColorGroup group) {
  final l10n = context.l10n;
  return switch (group) {
    ColorGroup.red => l10n.colorGroupRed,
    ColorGroup.orange => l10n.colorGroupOrange,
    ColorGroup.yellow => l10n.colorGroupYellow,
    ColorGroup.green => l10n.colorGroupGreen,
    ColorGroup.blue => l10n.colorGroupBlue,
    ColorGroup.purple => l10n.colorGroupPurple,
    ColorGroup.pink => l10n.colorGroupPink,
    ColorGroup.light => l10n.colorGroupLight,
    ColorGroup.dark => l10n.colorGroupDark,
    ColorGroup.gray => l10n.colorGroupGray,
  };
}
