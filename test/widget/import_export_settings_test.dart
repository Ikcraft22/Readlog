import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/l10n/context_localizations.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/import_export_settings_screen.dart';

Widget _wrap(Widget home) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<ReadlogRepository> _repository(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database);
  await tester.runAsync(() => repository.reloadAll());
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  return repository;
}

Finder _group(String name) => find.byKey(ValueKey('export-group-$name'));

Finder _groupCheckbox(String name) =>
    find.descendant(of: _group(name), matching: find.byType(Checkbox));

bool? _checked(WidgetTester tester, String name) =>
    tester.widget<Checkbox>(_groupCheckbox(name)).value;

void main() {
  testWidgets('shows export content list and the import platforms', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(
      _wrap(ImportExportSettingsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    final l10n = tester.element(find.byType(ImportExportSettingsScreen)).l10n;

    expect(find.text(l10n.exportSection.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.importSection.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.exportGroupBooks), findsOneWidget);
    expect(find.text(l10n.exportGroupReading), findsOneWidget);
    expect(find.text(l10n.exportGroupLibrary), findsOneWidget);
    expect(find.text(l10n.exportGroupAccount), findsOneWidget);
    expect(find.text(l10n.exportLibrary), findsOneWidget);

    expect(find.text(l10n.importFromGoodreads), findsOneWidget);
    expect(find.text(l10n.importFromStoryGraph), findsOneWidget);
    expect(find.text(l10n.importFromBookmory), findsOneWidget);
    expect(find.text(l10n.importFromReadlog), findsOneWidget);
    expect(find.text(l10n.settingsKoboSync), findsOneWidget);
  });

  testWidgets('checking reading re-includes books', (tester) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(
      _wrap(ImportExportSettingsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    // Todo marcado por defecto.
    expect(_checked(tester, 'books'), isTrue);
    expect(_checked(tester, 'reading'), isTrue);

    // Con Lectura activa, Libros no se puede desmarcar.
    await tester.tap(_group('books'));
    await tester.pumpAndSettle();
    expect(_checked(tester, 'books'), isTrue);

    // Se desmarcan ambos y al volver a marcar Lectura, Libros vuelve solo.
    await tester.tap(_group('reading'));
    await tester.pumpAndSettle();
    await tester.tap(_group('books'));
    await tester.pumpAndSettle();
    expect(_checked(tester, 'books'), isFalse);
    expect(_checked(tester, 'reading'), isFalse);

    await tester.tap(_group('reading'));
    await tester.pumpAndSettle();
    expect(_checked(tester, 'reading'), isTrue);
    expect(_checked(tester, 'books'), isTrue);
  });

  testWidgets('tapping a platform opens its instructions sheet', (
    tester,
  ) async {
    final repository = await _repository(tester);
    await tester.pumpWidget(
      _wrap(ImportExportSettingsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    final l10n = tester.element(find.byType(ImportExportSettingsScreen)).l10n;

    await tester.tap(find.text(l10n.importFromGoodreads));
    await tester.pumpAndSettle();

    expect(find.text(l10n.importInstructionsGoodreads), findsOneWidget);
    expect(find.text(l10n.selectFile), findsOneWidget);
  });
}
