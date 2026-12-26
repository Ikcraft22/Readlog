import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
import '../../core/theme/readlog_theme.dart';

/// Rutas de Configuración. `app.dart` las registra con `settingsRoutes`.
abstract final class SettingsRoutes {
  static const root = '/settings';
  static const sync = '/settings/sync';
  static const importExport = '/settings/import-export';
  static const catalogKeys = '/settings/catalog-keys';
  static const bookSources = '/settings/book-sources';
  static const theme = '/settings/theme';
  static const background = '/settings/background';
  static const shelf = '/settings/shelf';
  static const readingSpeed = '/settings/reading-speed';
  static const calendar = '/settings/calendar';
  static const profileDesign = '/settings/profile-design';
  static const coverColors = '/settings/cover-colors';
  static const reminders = '/settings/reminders';
  static const account = '/settings/account';
  static const notifications = '/settings/notifications';
  static const koboSync = '/settings/kobo-sync';
  static const about = '/settings/about';
  static const homeWidgets = '/settings/home-widgets';
  static const shelves = '/settings/shelves';
  static const genres = '/settings/genres';
  static const tags = '/settings/tags';

  /// Pantalla provisional de una fila cuya tarea J aún no se construye.
  static String soon(String id) => '/settings/soon/$id';

  // Rutas que ya existen fuera de Configuración.
  static const series = '/library/series';
  static const tidyLibrary = '/library/tidy';
  static const quotes = '/library/quotes';
  static const purchases = '/library/purchases';
  static const goals = '/profile/goals';
}

/// Secciones del índice. Una sección sin filas no se muestra.
enum SettingsSection { account, appearance, library, reading, devices, help }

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
    final tokens = normalizeSearchText(query)
        .split(' ')
        .where((token) => token.isNotEmpty);
    final haystack = normalizeSearchText(
      isNested ? title : '$title ${subtitle ?? ''} $keywords',
    );
    return tokens.every(haystack.contains);
  }
}

/// Resumen de una línea para el subtítulo de la fila del índice, por ejemplo
/// «Portada · Estante · M».
String shelfDisplaySummary(AppSettings settings) =>
    '${settings.viewMode.label} · ${settings.layoutMode.label} · '
    '${settings.bookHeight.label}';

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
      SettingsSection.devices => context.l10n.settingsSectionDevices,
      SettingsSection.help => context.l10n.settingsSectionHelp,
    };

String _backgroundLabel(BuildContext context, String pattern) =>
    context.localizedBackgroundName(pattern);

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
  final shelfTitle = l10n.shelvesAndDisplay;
  final speedTitle = l10n.readingSpeed;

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
    SettingsEntry(
      id: 'notifications',
      section: SettingsSection.account,
      icon: Icons.notifications_outlined,
      title: l10n.settingsNotifications,
      subtitle: l10n.settingsNotificationsSubtitle,
      keywords: l10n.settingsKeywordsReminders,
      route: SettingsRoutes.notifications,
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
      subtitle: shelfDisplaySummary(settings),
      keywords: l10n.settingsKeywordsShelf,
      route: SettingsRoutes.shelf,
    ),
    SettingsEntry(
      id: 'language',
      section: SettingsSection.appearance,
      icon: Icons.language_outlined,
      title: l10n.language,
      subtitle: l10n.settingsLanguageSubtitle,
      route: SettingsRoutes.soon('language'),
    ),
    SettingsEntry(
      id: 'profile-design',
      section: SettingsSection.appearance,
      icon: Icons.dashboard_customize_outlined,
      title: l10n.settingsProfileDesign,
      subtitle: l10n.settingsProfileDesignSubtitle,
      route: SettingsRoutes.profileDesign,
    ),
    SettingsEntry(
      id: 'calendar-display',
      section: SettingsSection.appearance,
      icon: Icons.calendar_month_outlined,
      title: l10n.settingsCalendarDisplay,
      subtitle: l10n.settingsCalendarDisplaySubtitle,
      route: SettingsRoutes.calendar,
    ),
    SettingsEntry(
      id: 'cover-colors',
      section: SettingsSection.appearance,
      icon: Icons.color_lens_outlined,
      title: l10n.settingsCoverColors,
      subtitle: l10n.settingsCoverColorsSubtitle,
      route: SettingsRoutes.coverColors,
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
      id: 'book-sources',
      section: SettingsSection.library,
      icon: Icons.travel_explore_outlined,
      title: l10n.bookSources,
      subtitle: l10n.bookSourcesSubtitle,
      keywords: l10n.settingsKeywordsBookSources,
      route: SettingsRoutes.bookSources,
    ),
    SettingsEntry(
      id: 'shelves',
      section: SettingsSection.library,
      icon: Icons.shelves,
      title: l10n.shelves,
      route: SettingsRoutes.shelves,
    ),
    SettingsEntry(
      id: 'genres',
      section: SettingsSection.library,
      icon: Icons.category_outlined,
      title: l10n.genres,
      route: SettingsRoutes.genres,
    ),
    SettingsEntry(
      id: 'tags',
      section: SettingsSection.library,
      icon: Icons.label_outline,
      title: l10n.tags,
      route: SettingsRoutes.tags,
    ),
    SettingsEntry(
      id: 'series',
      section: SettingsSection.library,
      icon: Icons.auto_stories_outlined,
      title: l10n.series,
      subtitle: l10n.settingsSeriesSubtitle,
      route: SettingsRoutes.series,
    ),
    SettingsEntry(
      id: 'sort-library',
      section: SettingsSection.library,
      icon: Icons.sort_rounded,
      title: l10n.settingsSortLibrary,
      subtitle: l10n.settingsSortLibrarySubtitle,
      route: SettingsRoutes.tidyLibrary,
    ),
    SettingsEntry(
      id: 'reading-speed',
      section: SettingsSection.reading,
      icon: Icons.speed_rounded,
      title: speedTitle,
      subtitle: l10n.readingSpeedSubtitle(
        '${settings.readingSpeedPagesPerHour}',
        (60 / settings.readingSpeedPagesPerHour)
            .toStringAsFixed(1)
            .replaceAll('.', ','),
      ),
      keywords: l10n.settingsKeywordsReadingSpeed,
      route: SettingsRoutes.readingSpeed,
    ),
    SettingsEntry(
      id: 'goals',
      section: SettingsSection.reading,
      icon: Icons.flag_outlined,
      title: l10n.readingGoals,
      route: SettingsRoutes.goals,
    ),
    SettingsEntry(
      id: 'quotes',
      section: SettingsSection.reading,
      icon: Icons.format_quote_rounded,
      title: l10n.settingsQuotesAndNotes,
      subtitle: l10n.settingsQuotesAndNotesSubtitle,
      route: SettingsRoutes.quotes,
    ),
    SettingsEntry(
      id: 'purchases',
      section: SettingsSection.reading,
      icon: Icons.receipt_long_outlined,
      title: l10n.settingsPurchaseRecords,
      subtitle: l10n.settingsPurchaseRecordsSubtitle,
      route: SettingsRoutes.purchases,
    ),
    SettingsEntry(
      id: 'summaries',
      section: SettingsSection.reading,
      icon: Icons.insights_outlined,
      title: l10n.settingsSummaries,
      subtitle: l10n.settingsSummariesSubtitle,
      route: SettingsRoutes.soon('summaries'),
    ),
    SettingsEntry(
      id: 'kobo-sync',
      section: SettingsSection.devices,
      icon: Icons.tablet_outlined,
      title: l10n.settingsKoboSync,
      route: SettingsRoutes.koboSync,
    ),
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
      SettingsEntry(
        id: 'home-widgets',
        section: SettingsSection.devices,
        icon: Icons.widgets_outlined,
        title: l10n.settingsHomeWidgets,
        subtitle: l10n.settingsHomeWidgetsSubtitle,
        route: SettingsRoutes.homeWidgets,
      ),
    SettingsEntry(
      id: 'tips',
      section: SettingsSection.help,
      icon: Icons.lightbulb_outline,
      title: l10n.settingsTips,
      subtitle: l10n.settingsTipsSubtitle,
      route: SettingsRoutes.soon('tips'),
    ),
    SettingsEntry(
      id: 'previous-updates',
      section: SettingsSection.help,
      icon: Icons.history_rounded,
      title: l10n.settingsPreviousUpdates,
      subtitle: l10n.settingsPreviousUpdatesSubtitle,
      route: SettingsRoutes.soon('previous-updates'),
    ),
    SettingsEntry(
      id: 'suggestions',
      section: SettingsSection.help,
      icon: Icons.chat_bubble_outline,
      title: l10n.settingsSuggestions,
      subtitle: l10n.settingsSuggestionsSubtitle,
      route: SettingsRoutes.soon('suggestions'),
    ),
    SettingsEntry(
      id: 'about',
      section: SettingsSection.help,
      icon: Icons.info_outline,
      title: l10n.settingsAbout,
      subtitle: l10n.settingsAboutSubtitle,
      route: SettingsRoutes.about,
    ),
    SettingsEntry(
      id: 'terms',
      section: SettingsSection.help,
      icon: Icons.description_outlined,
      title: l10n.settingsTerms,
      subtitle: l10n.settingsTermsSubtitle,
      route: SettingsRoutes.soon('terms'),
    ),
    SettingsEntry(
      id: 'privacy',
      section: SettingsSection.help,
      icon: Icons.privacy_tip_outlined,
      title: l10n.settingsPrivacy,
      subtitle: l10n.settingsPrivacySubtitle,
      route: SettingsRoutes.soon('privacy'),
    ),

    // Ajustes que viven dentro de una subpantalla.
    SettingsEntry(
      id: 'nested-export',
      icon: Icons.upload_rounded,
      title: l10n.exportLibrary,
      parentTitle: importExportTitle,
      route: SettingsRoutes.importExport,
    ),
    for (final (id, title) in [
      ('goodreads', l10n.importFromGoodreads),
      ('storygraph', l10n.importFromStoryGraph),
      ('bookmory', l10n.importFromBookmory),
      ('readlog', l10n.importFromReadlog),
    ])
      SettingsEntry(
        id: 'nested-import-$id',
        icon: Icons.download_rounded,
        title: title,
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
    SettingsEntry(
      id: 'nested-reminder-time',
      icon: Icons.notifications_outlined,
      title: l10n.readingReminderTime,
      parentTitle: l10n.settingsNotifications,
      route: SettingsRoutes.notifications,
    ),
  ];
}
