import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/reading_reminder_service.dart';
import 'about_screen.dart';
import 'account_screen.dart';
import 'background_settings_screen.dart';
import 'book_sources_settings_screen.dart';
import 'calendar_settings_screen.dart';
import 'catalog_entries_screen.dart';
import 'catalog_keys_settings_screen.dart';
import 'cover_colors_screen.dart';
import 'home_widgets_settings_screen.dart';
import 'import_export_settings_screen.dart';
import 'kobo_sync_screen.dart';
import 'notifications_screen.dart';
import 'profile_design_screen.dart';
import 'reading_speed_settings_screen.dart';
import 'reminders_settings_screen.dart';
import 'settings_placeholder_screen.dart';
import 'settings_screen.dart';
import 'shelf_settings_screen.dart';
import 'shelves_settings_screen.dart';
import 'sync_settings_screen.dart';
import 'theme_settings_screen.dart';

/// Rutas `/settings` y sus subpantallas. `app.dart` solo las registra.
List<GoRoute> settingsRoutes({
  required ReadlogRepository repository,
  ReadingReminderScheduler? reminderScheduler,
  AppVersionLoader? appVersionLoader,
}) => [
  GoRoute(
    path: '/settings',
    builder: (_, _) => SettingsScreen(
      repository: repository,
      appVersionLoader: appVersionLoader,
    ),
    routes: [
      GoRoute(
        path: 'sync',
        builder: (_, _) => SyncSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'import-export',
        builder: (_, _) => ImportExportSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'catalog-keys',
        builder: (_, _) => CatalogKeysSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'book-sources',
        builder: (_, _) => BookSourcesSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'theme',
        builder: (_, _) => ThemeSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'background',
        builder: (_, _) => BackgroundSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'shelf',
        builder: (_, _) => ShelfSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'calendar',
        builder: (_, _) => CalendarSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'cover-colors',
        builder: (_, _) => CoverColorsScreen(repository: repository),
      ),
      GoRoute(
        path: 'profile-design',
        builder: (_, _) => ProfileDesignScreen(repository: repository),
      ),
      GoRoute(
        path: 'reading-speed',
        builder: (_, _) => ReadingSpeedSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'account',
        builder: (_, _) => AccountScreen(repository: repository),
      ),
      GoRoute(
        path: 'notifications',
        builder: (_, _) => NotificationsScreen(repository: repository),
      ),
      GoRoute(
        path: 'soon/:id',
        builder: (_, state) => SettingsPlaceholderScreen(
          repository: repository,
          entryId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: 'reminders',
        builder: (_, _) => RemindersSettingsScreen(
          repository: repository,
          reminderScheduler: reminderScheduler,
        ),
      ),
      GoRoute(
        path: 'kobo-sync',
        builder: (_, _) => KoboSyncScreen(repository: repository),
      ),
      GoRoute(
        path: 'home-widgets',
        builder: (_, _) => const HomeWidgetsSettingsScreen(),
      ),
      GoRoute(
        path: 'about',
        builder: (_, _) => AboutScreen(appVersionLoader: appVersionLoader),
      ),
      GoRoute(
        path: 'shelves',
        builder: (_, _) => ShelvesSettingsScreen(repository: repository),
      ),
      GoRoute(
        path: 'genres',
        builder: (_, _) => CatalogEntriesSettingsScreen(
          repository: repository,
          kind: CatalogEntryKind.genre,
        ),
      ),
      GoRoute(
        path: 'tags',
        builder: (_, _) => CatalogEntriesSettingsScreen(
          repository: repository,
          kind: CatalogEntryKind.tag,
        ),
      ),
    ],
  ),
];
