import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/google_drive_sync_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

class _FakeDrive extends GoogleDriveSyncService {
  _FakeDrive({this.failDelete = false});

  final bool failDelete;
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
  Future<void> deleteAllUserFiles() async {
    deleteCalls++;
    if (failDelete) throw StateError('simulated drive failure');
  }

  @override
  Future<void> signOut() async => signOutCalls++;
}

void main() {
  final timestamp = DateTime.utc(2025, 1, 1);

  Future<(AppDatabase, ReadlogRepository)> create(_FakeDrive drive) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(
      database: database,
      driveService: drive,
    );
    await repository.initialize();
    await repository.upsertBook(
      Book(
        id: 'book-1',
        title: 'Libro',
        authors: const ['Autora'],
        shelfId: 'shelf_reading',
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      cacheCover: false,
    );
    await repository.updateProfile(
      repository.profile.copyWith(displayName: 'Otra persona'),
    );
    await repository.updateSettings(
      repository.settings.copyWith(remindersEnabled: true),
    );
    return (database, repository);
  }

  test('deleteAllData vacía la biblioteca y restaura valores por defecto', () async {
    final drive = _FakeDrive();
    final (database, repository) = await create(drive);
    try {
      final error = await repository.deleteAllData();

      expect(error, isNull);
      expect(repository.books, isEmpty);
      expect(repository.shelves.map((s) => s.id), contains('shelf_reading'));
      expect(repository.shelves, hasLength(5));
      expect(repository.profile.displayName, const UserProfile().displayName);
      expect(repository.settings.remindersEnabled, isFalse);
      expect(await database.select(database.pendingSyncOpsTable).get(), isEmpty);
      // Tras recargar desde la base, los ajustes siguen por defecto.
      await repository.reloadAll();
      expect(repository.profile.displayName, const UserProfile().displayName);
      expect(repository.settings.remindersEnabled, isFalse);
      expect(drive.deleteCalls, 0);
    } finally {
      await database.close();
    }
  });

  test('conservar la copia de Drive cierra la sesión para no restaurarla', () async {
    final drive = _FakeDrive();
    final (database, repository) = await create(drive);
    try {
      await repository.connectGoogleDrive();
      expect(repository.driveAccount, isNotNull);

      final error = await repository.deleteAllData();

      expect(error, isNull);
      expect(drive.deleteCalls, 0);
      expect(drive.signOutCalls, 1);
      expect(repository.driveAccount, isNull);
      expect(repository.books, isEmpty);
    } finally {
      await database.close();
    }
  });

  test('borrar la copia de Drive no cierra la sesión', () async {
    final drive = _FakeDrive();
    final (database, repository) = await create(drive);
    try {
      await repository.connectGoogleDrive();

      final error = await repository.deleteAllData(deleteDriveCopy: true);

      expect(error, isNull);
      expect(drive.deleteCalls, 1);
      expect(drive.signOutCalls, 0);
      expect(repository.books, isEmpty);
    } finally {
      await database.close();
    }
  });

  test('si Drive falla, devuelve el error pero borra lo local y cierra sesión', () async {
    final drive = _FakeDrive(failDelete: true);
    final (database, repository) = await create(drive);
    try {
      await repository.connectGoogleDrive();

      final error = await repository.deleteAllData(deleteDriveCopy: true);

      expect(error, isA<StateError>());
      expect(repository.books, isEmpty);
      expect(repository.driveAccount, isNull);
    } finally {
      await database.close();
    }
  });
}
