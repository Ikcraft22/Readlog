import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/google_drive_sync_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/account_screen.dart';

class _FakeDrive extends GoogleDriveSyncService {
  int deleteCalls = 0;
  int signOutCalls = 0;

  @override
  Future<DriveSyncAccount?> getSavedAccount() async => null;

  @override
  Future<DriveSyncAccount> signIn({String? desktopClientIdOverride}) async =>
      const DriveSyncAccount(email: 'reader@example.test');

  @override
  Future<List<SyncSnapshot>> pullRemoteDeviceSnapshots({
    String? tokenOverride,
  }) async => const [];

  @override
  Future<void> pushDeviceSnapshot(
    SyncSnapshot snapshot, {
    String? tokenOverride,
  }) async {}

  @override
  Future<void> deleteAllUserFiles() async => deleteCalls++;

  @override
  Future<void> signOut() async => signOutCalls++;
}

final _timestamp = DateTime.utc(2025, 1, 1);

Future<(AppDatabase, ReadlogRepository, _FakeDrive)> _setup(
  WidgetTester tester, {
  required bool driveConnected,
}) async {
  tester.view.physicalSize = const Size(1000, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final drive = _FakeDrive();
  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database, driveService: drive);
  await tester.runAsync(() async {
    await repository.initialize();
    await repository.upsertBook(
      Book(
        id: 'book-1',
        title: 'Libro',
        authors: const ['Autora'],
        shelfId: 'shelf_reading',
        createdAt: _timestamp,
        updatedAt: _timestamp,
      ),
      cacheCover: false,
    );
    if (driveConnected) await repository.connectGoogleDrive();
  });
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  return (database, repository, drive);
}

/// Router con Cuenta y Biblioteca, para probar context.pop() y context.go().
GoRouter _router(ReadlogRepository repository) => GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, _) => Scaffold(
        body: Center(
          child: ElevatedButton(
            key: const ValueKey('open-account'),
            onPressed: () => context.push('/account'),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
    GoRoute(
      path: '/account',
      builder: (_, _) => AccountScreen(repository: repository),
    ),
    GoRoute(
      path: '/library',
      builder: (_, _) => const Scaffold(body: Text('Biblioteca')),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
);

void main() {
  testWidgets('guardar actualiza el perfil y vuelve atrás', (tester) async {
    final (_, repository, _) = await _setup(tester, driveConnected: false);
    await tester.pumpWidget(_app(_router(repository)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-account')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Nueva Lectora');
    await tester.enterText(find.byType(TextField).at(1), 'nueva');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(repository.profile.displayName, 'Nueva Lectora');
    expect(repository.profile.username, 'nueva');
    expect(find.text('Perfil guardado'), findsOneWidget);
    expect(find.byType(AccountScreen), findsNothing);
  });

  testWidgets('cerrar sesión desconecta Drive y conserva los datos locales', (
    tester,
  ) async {
    final (_, repository, drive) = await _setup(tester, driveConnected: true);
    await tester.pumpWidget(_app(_router(repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-account')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cerrar sesión').first);
    await tester.tap(find.text('Cerrar sesión').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(repository.driveAccount, isNull);
    expect(drive.signOutCalls, 1);
    expect(repository.books.map((b) => b.id), contains('book-1'));
    expect(find.text('Sesión cerrada'), findsOneWidget);
  });

  testWidgets('eliminar datos exige palabra y solo borra Drive si se elige', (
    tester,
  ) async {
    final (_, repository, drive) = await _setup(tester, driveConnected: true);
    await tester.pumpWidget(_app(_router(repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-account')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Eliminar cuenta').first);
    await tester.tap(find.text('Eliminar cuenta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    // Palabra incorrecta: no avanza.
    await tester.enterText(find.byType(TextField).last, 'borrar');
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar'), findsNothing);
    expect(repository.books, isNotEmpty);

    // Palabra correcta y borrar también la copia de Drive.
    await tester.tap(find.text('Eliminar cuenta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'eliminar');
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(drive.deleteCalls, 1);
    expect(repository.books, isEmpty);
    expect(find.text('Biblioteca'), findsOneWidget);
  });

  testWidgets('eliminar datos con "Conservar copia" no toca la copia de Drive', (
    tester,
  ) async {
    final (_, repository, drive) = await _setup(tester, driveConnected: true);
    await tester.pumpWidget(_app(_router(repository)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-account')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Eliminar cuenta').first);
    await tester.tap(find.text('Eliminar cuenta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'eliminar');
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Conservar copia'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(drive.deleteCalls, 0);
    expect(drive.signOutCalls, 1);
    expect(repository.books, isEmpty);
  });
}
