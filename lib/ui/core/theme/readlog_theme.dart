import 'package:flutter/material.dart';

import '../../../domain/models/goal_and_profile.dart';

class ThemePresetInfo {
  const ThemePresetInfo({
    required this.id,
    required this.isDark,
    required this.background,
    required this.surface,
    required this.accent,
    required this.onSurface,
  });

  final String id;
  final bool isDark;
  final Color background;
  final Color surface;
  final Color accent;
  final Color onSurface;
}

class ReadlogTheme {
  ReadlogTheme._();

  static const List<ThemePresetInfo> presets = [
    ThemePresetInfo(
      id: 'midnight',
      isDark: true,
      background: Color(0xFF0E1117),
      surface: Color(0xFF171C26),
      accent: Color(0xFF6C8EF5),
      onSurface: Color(0xFFE6EAF2),
    ),
    ThemePresetInfo(
      id: 'obsidian',
      isDark: true,
      background: Color(0xFF12100E),
      surface: Color(0xFF1E1A17),
      accent: Color(0xFFF4A261),
      onSurface: Color(0xFFF2EAE1),
    ),
    ThemePresetInfo(
      id: 'forest',
      isDark: true,
      background: Color(0xFF0D1512),
      surface: Color(0xFF16221D),
      accent: Color(0xFF52B788),
      onSurface: Color(0xFFE5F0EA),
    ),
    ThemePresetInfo(
      id: 'plum',
      isDark: true,
      background: Color(0xFF14101B),
      surface: Color(0xFF201A2B),
      accent: Color(0xFFB388EB),
      onSurface: Color(0xFFEDE8F5),
    ),
    ThemePresetInfo(
      id: 'parchment',
      isDark: false,
      background: Color(0xFFF8F4EC),
      surface: Color(0xFFFFFFFF),
      accent: Color(0xFF8B5E3C),
      onSurface: Color(0xFF2B241E),
    ),
    ThemePresetInfo(
      id: 'paper',
      isDark: false,
      background: Color(0xFFF4F6FA),
      surface: Color(0xFFFFFFFF),
      accent: Color(0xFF3F66D6),
      onSurface: Color(0xFF182030),
    ),
  ];

  static ThemePresetInfo infoForCustom(CustomTheme theme) => ThemePresetInfo(
    id: theme.id,
    isDark: theme.isDark,
    background: Color(theme.colors[0]),
    surface: Color(theme.colors[1]),
    accent: Color(theme.colors[2]),
    onSurface: Color(theme.colors[3]),
  );

  static ThemePresetInfo _presetFor(AppSettings settings) {
    for (final theme in settings.customThemes) {
      if (theme.id == settings.themePreset && theme.colors.length >= 4) {
        return infoForCustom(theme);
      }
    }
    if (settings.themePreset == 'custom' && settings.customColors.length >= 4) {
      return ThemePresetInfo(
        id: 'custom',
        isDark: settings.isDarkMode,
        background: Color(settings.customColors[0]),
        surface: Color(settings.customColors[1]),
        accent: Color(settings.customColors[2]),
        onSurface: Color(settings.customColors[3]),
      );
    }
    return presets.firstWhere(
      (preset) => preset.id == settings.themePreset,
      orElse: () => presets.first,
    );
  }

  static Color backgroundColorFor(AppSettings settings) =>
      _presetFor(settings).background;

  static ThemeData buildTheme(AppSettings settings) {
    final preset = _presetFor(settings);

    final brightness = preset.isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.accent,
      brightness: brightness,
      surface: preset.surface,
      primary: preset.accent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: settings.backgroundPattern == 'none'
          ? preset.background
          : Colors.transparent,
      cardTheme: CardThemeData(
        color: preset.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: preset.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: preset.background,
        foregroundColor: preset.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: preset.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: preset.onSurface.withValues(alpha: 0.14),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: preset.onSurface.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: preset.accent, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: preset.surface,
        selectedColor: preset.accent.withValues(alpha: 0.22),
        side: BorderSide(color: preset.onSurface.withValues(alpha: 0.12)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: preset.surface,
        contentTextStyle: TextStyle(color: preset.onSurface),
      ),
    );
  }
}
