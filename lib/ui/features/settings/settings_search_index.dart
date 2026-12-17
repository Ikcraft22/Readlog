import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/theme/readlog_theme.dart';
import 'reminders_settings_screen.dart';

/// Rutas de Configuración. `app.dart` las registra con `settingsRoutes`.
abstract final class SettingsRoutes {
  static const root = '/settings';
  static const sync = '/settings/sync';
  static const importExport = '/settings/import-export';
  static const catalogKeys = '/settings/catalog-keys';
  static const theme = '/settings/theme';
  static const background = '/settings/background';
  static const shelf = '/settings/shelf';
  static const readingSpeed = '/settings/reading-speed';
  static const reminders = '/settings/reminders';
}

/// Secciones del índice. Una sección sin filas no se muestra.
enum SettingsSection { account, appearance, library, reading }

/// Una fila del índice o un ajuste anidado dentro de una subpantalla.
/// Es el único índice de búsqueda de Configuración.
class SettingsEntry {
  const SettingsEntry({
    required this.id,
    required this.title,
    required this.route,
    required this.icon,
    this.subtitle,
    this.keywords = '',
    this.section,
    this.parentTitle,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String route;
  final IconData icon;

  /// Sinónimos separados por espacios (vienen del ARB).
  final String keywords;

  /// Sección del índice. Nula en los ajustes anidados.
  final SettingsSection? section;

  /// Título de la subpantalla que contiene un ajuste anidado.
  final String? parentTitle;

  bool get isNested => parentTitle != null;

  /// Todas las palabras de la consulta deben aparecer en el título, el
  /// subtítulo o los sinónimos (los anidados solo buscan por su título).
  bool matches(String query) {
    final tokens = normalizeSearchText(
      query,
    ).split(' ').where((token) => token.isNotEmpty);
    final haystack = normalizeSearchText(
      isNested ? title : '$title ${subtitle ?? ''} $keywords',
    );
    return tokens.every(haystack.contains);
  }
}

/// Minúsculas y sin tildes, para que "estanteria" encuentre "Estantería".
String normalizeSearchText(String input) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñ';
  const to = 'aaaaeeeeiiiioooouuuun';
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index == -1 ? char : to[index]);
  }
  return buffer.toString();
}

String settingsSectionLabel(BuildContext context, SettingsSection section) =>
    switch (section) {
      SettingsSection.account => context.l10n.settingsSectionAccount,
      SettingsSection.appearance => context.l10n.settingsSectionAppearance,
      SettingsSection.library => context.l10n.library,
      SettingsSection.reading => context.l10n.settingsSectionReading,
    };

String _backgroundLabel(BuildContext context, String pattern) =>
    switch (pattern) {
      'dots' => context.l10n.backgroundDots,
      'lines' => context.l10n.backgroundLines,
      'paper' => context.l10n.backgroundPaper,
      _ => context.l10n.backgroundNone,
    };

/// Filas del índice, en orden, seguidas de los ajustes anidados.
/// Solo incluye destinos que existen: nunca una fila muerta.
List<SettingsEntry> buildSettingsEntries(
  BuildContext context,
  ReadlogRepository repository,
) {
  final l10n = context.l10n;
  final settings = repository.settings;
  final syncTitle = l10n.synchronization;
  final importExportTitle = l10n.importExport;
  final catalogKeysTitle = l10n.catalogKeys;
  final themeTitle = l10n.theme;
  final backgroundTitle = l10n.backgrounds;
  final shelfTitle = l10n.bookshelfSettings;
  final speedTitle = l10n.readingSpeed;
  final remindersTitle = l10n.readingReminders;

  return [
    SettingsEntry(
      id: 'sync',
      section: SettingsSection.account,
      icon: Icons.cloud_outlined,
      title: syncTitle,
      subtitle:
          repository.syncError ??
          (repository.driveAccount == null
              ? l10n.driveNotConnected
              : l10n.driveAccount(repository.driveAccount!.email)),
      keywords: l10n.settingsKeywordsSync,
      route: SettingsRoutes.sync,
    ),
    if (settingsRemindersSupported)
      SettingsEntry(
        id: 'reminders',
        section: SettingsSection.account,
        icon: Icons.notifications_outlined,
        title: remindersTitle,
        subtitle: l10n.readingRemindersDescription,
        keywords: l10n.settingsKeywordsReminders,
        route: SettingsRoutes.reminders,
      ),
    SettingsEntry(
      id: 'theme',
      section: SettingsSection.appearance,
      icon: Icons.palette_outlined,
      title: themeTitle,
      subtitle: context.localizedThemePresetName(settings.themePreset),
      keywords: l10n.settingsKeywordsTheme,
      route: SettingsRoutes.theme,
    ),
    SettingsEntry(
      id: 'background',
      section: SettingsSection.appearance,
      icon: Icons.wallpaper_outlined,
      title: backgroundTitle,
      subtitle: _backgroundLabel(context, settings.backgroundPattern),
      keywords: l10n.settingsKeywordsBackground,
      route: SettingsRoutes.background,
    ),
    SettingsEntry(
      id: 'shelf',
      section: SettingsSection.appearance,
      icon: Icons.collections_bookmark_outlined,
      title: shelfTitle,
      subtitle: l10n.settingsShelfSubtitle,
      keywords: l10n.settingsKeywordsShelf,
      route: SettingsRoutes.shelf,
    ),
    SettingsEntry(
      id: 'import-export',
      section: SettingsSection.library,
      icon: Icons.swap_vert_rounded,
      title: importExportTitle,
      subtitle: l10n.importExportSubtitle,
      keywords: l10n.settingsKeywordsImportExport,
      route: SettingsRoutes.importExport,
    ),
    SettingsEntry(
      id: 'catalog-keys',
      section: SettingsSection.library,
      icon: Icons.key_outlined,
      title: catalogKeysTitle,
      subtitle: l10n.googleBooksOptional,
      keywords: l10n.settingsKeywordsCatalogKeys,
      route: SettingsRoutes.catalogKeys,
    ),
    SettingsEntry(
      id: 'reading-speed',
      section: SettingsSection.reading,
      icon: Icons.speed_rounded,
      title: speedTitle,
      subtitle: l10n.pagesPerHour('${settings.readingSpeedPagesPerHour}'),
      keywords: l10n.settingsKeywordsReadingSpeed,
      route: SettingsRoutes.readingSpeed,
    ),

    // Ajustes que viven dentro de una subpantalla.
    SettingsEntry(
      id: 'nested-export',
      icon: Icons.upload_rounded,
      title: l10n.exportLibrary,
      parentTitle: importExportTitle,
      route: SettingsRoutes.importExport,
    ),
    SettingsEntry(
      id: 'nested-import-csv',
      icon: Icons.download_rounded,
      title: l10n.importCsvZip,
      parentTitle: importExportTitle,
      route: SettingsRoutes.importExport,
    ),
    SettingsEntry(
      id: 'nested-import-kobo',
      icon: Icons.menu_book_outlined,
      title: l10n.importKoboDatabase,
      parentTitle: importExportTitle,
      route: SettingsRoutes.importExport,
    ),
    SettingsEntry(
      id: 'nested-google-books',
      icon: Icons.key_outlined,
      title: l10n.googleBooks,
      parentTitle: catalogKeysTitle,
      route: SettingsRoutes.catalogKeys,
    ),
    SettingsEntry(
      id: 'nested-custom-theme',
      icon: Icons.palette_outlined,
      title: l10n.customTheme,
      parentTitle: themeTitle,
      route: SettingsRoutes.theme,
    ),
    for (final preset in ReadlogTheme.presets)
      SettingsEntry(
        id: 'nested-theme-${preset.id}',
        icon: Icons.palette_outlined,
        title: context.localizedThemePresetName(preset.id),
        parentTitle: themeTitle,
        route: SettingsRoutes.theme,
      ),
    for (final (id, label) in [
      ('background-color', l10n.themeBackgroundColor),
      ('surface-color', l10n.themeSurfaceColor),
      ('accent-color', l10n.themeAccentColor),
      ('text-color', l10n.themeTextColor),
    ])
      SettingsEntry(
        id: 'nested-$id',
        icon: Icons.palette_outlined,
        title: label,
        parentTitle: themeTitle,
        route: SettingsRoutes.theme,
      ),
    SettingsEntry(
      id: 'nested-background-pattern',
      icon: Icons.wallpaper_outlined,
      title: l10n.backgroundPattern,
      parentTitle: backgroundTitle,
      route: SettingsRoutes.background,
    ),
    for (final (id, label) in [
      ('shelf-wood', l10n.shelfWoodLabel),
      ('shelf-lighting', l10n.shelfLightingLabel),
      ('shelf-wall', l10n.shelfWallLabel),
    ])
      SettingsEntry(
        id: 'nested-$id',
        icon: Icons.collections_bookmark_outlined,
        title: label,
        parentTitle: shelfTitle,
        route: SettingsRoutes.shelf,
      ),
    SettingsEntry(
      id: 'nested-speed-adjustment',
      icon: Icons.speed_rounded,
      title: l10n.readingSpeedAdjustment,
      parentTitle: speedTitle,
      route: SettingsRoutes.readingSpeed,
    ),
    if (settingsRemindersSupported)
      SettingsEntry(
        id: 'nested-reminder-time',
        icon: Icons.notifications_outlined,
        title: l10n.readingReminderTime,
        parentTitle: remindersTitle,
        route: SettingsRoutes.reminders,
      ),
  ];
}
