import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/theme/readlog_theme.dart';
import 'package:readlog/ui/features/settings/about_screen.dart';
import 'package:readlog/ui/features/settings/background_settings_screen.dart';
import 'package:readlog/ui/features/settings/catalog_keys_settings_screen.dart';
import 'package:readlog/ui/features/settings/import_export_settings_screen.dart';
import 'package:readlog/ui/features/settings/reading_speed_settings_screen.dart';
import 'package:readlog/ui/features/settings/settings_placeholder_screen.dart';
import 'package:readlog/ui/features/settings/settings_routes.dart';
import 'package:readlog/ui/features/settings/settings_screen.dart';
import 'package:readlog/ui/features/settings/shelf_settings_screen.dart';
import 'package:readlog/ui/features/settings/sync_settings_screen.dart';
import 'package:readlog/ui/features/settings/theme_settings_screen.dart';

void main() {
  testWidgets('about shows the real app version', (tester) async {
    await tester.pumpWidget(
      _screenApp(AboutScreen(appVersionLoader: () async => '1.2.3')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Readlog v1.2.3'), findsOneWidget);
    expect(find.text('1.0.0'), findsNothing);
  });

  testWidgets('index shows profile, sections, rows and app version', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_settingsApp(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-profile-card')), findsOneWidget);
    expect(find.text('Lector de Readlog'), findsOneWidget);
    expect(find.text('@lector'), findsOneWidget);
    for (final section in ['CUENTA', 'APARIENCIA', 'BIBLIOTECA', 'LECTURA']) {
      expect(find.text(section), findsOneWidget);
    }
    // Secciones sin filas todavía no se muestran.
    expect(find.text('DISPOSITIVOS'), findsOneWidget);
    expect(find.text('AYUDA E INFORMACIÓN'), findsOneWidget);
    expect(find.text('Readlog v1.2.3'), findsOneWidget);
  });

  testWidgets('every row of the index opens its screen', (tester) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_settingsApp(repository));
    await tester.pumpAndSettle();

    final screens = <String, Type>{
      'sync': SyncSettingsScreen,
      'theme': ThemeSettingsScreen,
      'background': BackgroundSettingsScreen,
      'shelf': ShelfSettingsScreen,
      'import-export': ImportExportSettingsScreen,
      'catalog-keys': CatalogKeysSettingsScreen,
      'reading-speed': ReadingSpeedSettingsScreen,
    };
    for (final entry in screens.entries) {
      final row = find.byKey(ValueKey('settings-row-${entry.key}'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        find.byType(entry.value),
        findsOneWidget,
        reason: 'la fila ${entry.key} debe abrir ${entry.value}',
      );
      await _goBack(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    }
  });

  testWidgets('rows of later J tasks open the coming-soon screen', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_settingsApp(repository));
    await tester.pumpAndSettle();

    for (final id in [
      'language',
      'profile-design',
      'calendar-display',
      'cover-colors',
      'shelves',
      'genres',
      'tags',
      'summaries',
      'tips',
      'previous-updates',
      'suggestions',
      'terms',
      'privacy',
    ]) {
      final row = find.byKey(ValueKey('settings-row-$id'));
      expect(row, findsOneWidget, reason: 'falta la fila $id');
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPlaceholderScreen), findsOneWidget);
      expect(find.textContaining('Próximamente'), findsOneWidget);
      await _goBack(tester);
    }

    // Filas que apuntan a pantallas que ya existen fuera de Configuración.
    for (final id in [
      'notifications',
      'kobo-sync',
      'about',
      'series',
      'sort-library',
      'goals',
      'quotes',
      'purchases',
    ]) {
      expect(
        find.byKey(ValueKey('settings-row-$id')),
        findsOneWidget,
        reason: 'falta la fila $id',
      );
    }
  });

  testWidgets('search finds rows, nested settings and ignores accents', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_settingsApp(repository));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('settings-search'));

    await tester.enterText(search, 'fondos');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-row-background')), findsOneWidget);
    expect(find.text('Exportar biblioteca'), findsNothing);
    expect(find.byKey(const ValueKey('settings-profile-card')), findsNothing);

    // Ajuste anidado: vive dentro de "Importar y exportar".
    await tester.enterText(search, 'exportar biblioteca');
    await tester.pumpAndSettle();
    expect(find.text('Exportar biblioteca'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-row-nested-export')));
    await tester.pumpAndSettle();
    expect(find.byType(ImportExportSettingsScreen), findsOneWidget);
    await _goBack(tester);
    await tester.pumpAndSettle();

    // Sin tildes y por sinónimo.
    await tester.enterText(search, 'estanteria');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-row-shelf')), findsOneWidget);
    await tester.enterText(search, 'nube');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-row-sync')), findsOneWidget);

    await tester.enterText(search, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Sin resultados para «zzzz»'), findsOneWidget);
  });

  testWidgets('background pattern persists from its screen', (tester) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_screenApp(BackgroundSettingsScreen(
      repository: repository,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('background-pattern')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puntos').last);
    await tester.pumpAndSettle();
    expect(repository.settings.backgroundPattern, 'dots');
  });

  testWidgets('custom theme color persists from its screen', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = await _repository(tester);
    await tester.pumpWidget(_screenApp(ThemeSettingsScreen(
      repository: repository,
    )));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('theme-color-2')));
    await tester.tap(find.byKey(const ValueKey('theme-color-2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(repository.settings.themePreset, 'custom');
    expect(repository.settings.customColors[2], 0xFF123456);
  });

  testWidgets('reading speed presets and slider persist', (tester) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(_screenApp(ReadingSpeedSettingsScreen(
      repository: repository,
    )));
    await tester.pumpAndSettle();

    final preset = find.byKey(const ValueKey('reading-speed-65'));
    await tester.ensureVisible(preset);
    await tester.tap(preset);
    await tester.pumpAndSettle();
    expect(repository.settings.readingSpeedPagesPerHour, 65);

    final slider = find.byKey(const ValueKey('reading-speed-slider'));
    await tester.drag(slider, const Offset(50, 0));
    await tester.pumpAndSettle();
    expect(
      repository.settings.readingSpeedPagesPerHour,
      inInclusiveRange(10, 120),
    );
    expect(repository.settings.readingSpeedPagesPerHour, isNot(65));
  });

  test(
    'theme, background, and reading speed persist after reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-settings-test-',
      );
      final databaseFile = File(
        '${directory.path}${Platform.pathSeparator}readlog.sqlite',
      );
      final database = AppDatabase(NativeDatabase(databaseFile));
      final repository = ReadlogRepository(database: database);
      try {
        await repository.reloadAll();
        await repository.updateSettings(
          repository.settings.copyWith(
            themePreset: 'custom',
            isDarkMode: false,
            customColors: const [
              0xFFF8F4EC,
              0xFFFFFFFF,
              0xFF123456,
              0xFF2B241E,
            ],
            backgroundPattern: 'paper',
            readingSpeedPagesPerHour: 65,
          ),
        );
      } finally {
        repository.dispose();
        await database.close();
      }

      final reopenedDatabase = AppDatabase(NativeDatabase(databaseFile));
      final reopenedRepository = ReadlogRepository(database: reopenedDatabase);
      try {
        await reopenedRepository.reloadAll();
        expect(reopenedRepository.settings.themePreset, 'custom');
        expect(reopenedRepository.settings.customColors[2], 0xFF123456);
        expect(reopenedRepository.settings.backgroundPattern, 'paper');
        expect(reopenedRepository.settings.readingSpeedPagesPerHour, 65);
        expect(
          ReadlogTheme.backgroundColorFor(reopenedRepository.settings),
          const Color(0xFFF8F4EC),
        );
      } finally {
        reopenedRepository.dispose();
        await reopenedDatabase.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

/// Vuelve a la pantalla anterior de la pila (sin depender del botón de la barra).
Future<void> _goBack(WidgetTester tester) async {
  final context = tester.element(find.byType(Scaffold).last);
  Navigator.of(context).pop();
  await tester.pumpAndSettle();
}

Future<ReadlogRepository> _repository(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database);
  await repository.reloadAll();
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  return repository;
}

const _delegates = [
  ...AppLocalizations.localizationsDelegates,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Índice con todas las rutas `/settings/...` reales.
Widget _settingsApp(ReadlogRepository repository) => MaterialApp.router(
  localizationsDelegates: _delegates,
  supportedLocales: AppLocalizations.supportedLocales,
  routerConfig: GoRouter(
    initialLocation: '/settings',
    routes: settingsRoutes(
      repository: repository,
      appVersionLoader: () async => '1.2.3',
    ),
  ),
);

Widget _screenApp(Widget home) => MaterialApp(
  localizationsDelegates: _delegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
