import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/google_drive_sync_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

class SimulatedDriveService extends GoogleDriveSyncService {
  final List<SyncSnapshot> remoteSnapshots = [];
  bool failNextPush = false;
  Future<void> Function()? beforePull;

  @override
  Future<DriveSyncAccount?> getSavedAccount() async => null;

  @override
  Future<DriveSyncAccount> signIn({String? desktopClientIdOverride}) async =>
      const DriveSyncAccount(email: 'reader@example.test');

  @override
  Future<List<SyncSnapshot>> pullRemoteDeviceSnapshots({
    String? tokenOverride,
  }) async {
    await beforePull?.call();
    return List.of(remoteSnapshots);
  }

  @override
  Future<void> pushDeviceSnapshot(
    SyncSnapshot snapshot, {
    String? tokenOverride,
  }) async {
    if (failNextPush) {
      failNextPush = false;
      throw StateError('simulated upload failure');
    }
    remoteSnapshots.removeWhere((item) => item.deviceId == snapshot.deviceId);
    remoteSnapshots.add(snapshot);
  }
}

void main() {
  final timestamp = DateTime.utc(2025, 1, 1);

  Book makeBook({
    String id = 'book-1',
    String title = 'Libro inicial',
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => Book(
    id: id,
    title: title,
    authors: const ['Autora'],
    shelfId: 'shelf_reading',
    createdAt: timestamp,
    updatedAt: updatedAt ?? timestamp,
    deletedAt: deletedAt,
  );

  Future<(AppDatabase, ReadlogRepository)> createRepository(
    SimulatedDriveService drive,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(
      database: database,
      driveService: drive,
    );
    await repository.initialize();
    await database
        .into(database.appPreferencesTable)
        .insertOnConflictUpdate(
          AppPreferencesTableCompanion.insert(
            key: 'device_id',
            valueJson: '"device-a"',
            updatedAt: timestamp,
          ),
        );
    return (database, repository);
  }

  test('simultaneous updates use deviceId to resolve timestamp ties', () async {
    final drive = SimulatedDriveService();
    final (database, repository) = await createRepository(drive);
    final localBook = makeBook(title: 'Cambio local', updatedAt: timestamp);

    try {
      await repository.upsertBook(localBook, cacheCover: false);
      final localUpdatedAt =
          (await repository.buildSnapshot()).books.single.updatedAt;
      drive.remoteSnapshots.add(
        SyncSnapshot(
          exportedAt: timestamp,
          deviceId: 'device-z',
          books: [makeBook(title: 'Cambio remoto', updatedAt: localUpdatedAt)],
        ),
      );
      await repository.connectGoogleDrive();

      expect(repository.books.single.title, 'Cambio remoto');
      expect(
        (await database.select(database.pendingSyncOpsTable).get()),
        isEmpty,
      );
      expect(
        drive.remoteSnapshots.map((item) => item.deviceId),
        unorderedEquals(['device-a', 'device-z']),
      );
    } finally {
      repository.dispose();
      await database.close();
    }
  });

  test(
    'deletion tombstones are uploaded and retained in local storage',
    () async {
      final drive = SimulatedDriveService();
      final (database, repository) = await createRepository(drive);
      drive.remoteSnapshots.add(
        SyncSnapshot(
          exportedAt: timestamp,
          deviceId: 'device-z',
          books: [makeBook()],
        ),
      );

      try {
        await repository.upsertBook(makeBook(), cacheCover: false);
        await repository.deleteBooks(['book-1']);
        await repository.connectGoogleDrive();

        final merged = await repository.buildSnapshot();
        expect(repository.books, isEmpty);
        expect(merged.books.single.deletedAt, isNotNull);
        final ownSnapshot = drive.remoteSnapshots.singleWhere(
          (item) => item.deviceId == 'device-a',
        );
        expect(ownSnapshot.books.single.deletedAt, isNotNull);
      } finally {
        repository.dispose();
        await database.close();
      }
    },
  );

  test('offline changes are uploaded when Drive becomes available', () async {
    final drive = SimulatedDriveService();
    final (database, repository) = await createRepository(drive);

    try {
      await repository.upsertBook(
        makeBook(title: 'Creado sin conexión'),
        cacheCover: false,
      );
      expect(
        await database.select(database.pendingSyncOpsTable).get(),
        isNotEmpty,
      );

      await repository.connectGoogleDrive();

      expect(
        drive.remoteSnapshots.single.books.single.title,
        'Creado sin conexión',
      );
      expect(
        await database.select(database.pendingSyncOpsTable).get(),
        isEmpty,
      );
    } finally {
      repository.dispose();
      await database.close();
    }
  });

  test('failed upload keeps queued changes for a successful retry', () async {
    final drive = SimulatedDriveService()..failNextPush = true;
    final (database, repository) = await createRepository(drive);

    try {
      await repository.upsertBook(
        makeBook(title: 'Pendiente de subir'),
        cacheCover: false,
      );
      await repository.connectGoogleDrive();

      expect(repository.syncState, SyncConnectionState.offlinePending);
      expect(
        await database.select(database.pendingSyncOpsTable).get(),
        isNotEmpty,
      );
      expect(drive.remoteSnapshots, isEmpty);

      await repository.syncWithDrive();

      expect(
        drive.remoteSnapshots.single.books.single.title,
        'Pendiente de subir',
      );
      expect(
        await database.select(database.pendingSyncOpsTable).get(),
        isEmpty,
      );
      expect(repository.syncState, SyncConnectionState.idle);
    } finally {
      repository.dispose();
      await database.close();
    }
  });

  test(
    'local edits made during pull are not overwritten by that sync',
    () async {
      final drive = SimulatedDriveService();
      final (database, repository) = await createRepository(drive);

      try {
        await repository.upsertBook(
          makeBook(title: 'Edición inicial'),
          cacheCover: false,
        );
        drive.beforePull = () async {
          drive.beforePull = null;
          await repository.upsertBook(
            makeBook(title: 'Edición durante la sincronización'),
            cacheCover: false,
          );
        };

        await repository.connectGoogleDrive();

        expect(
          repository.books.single.title,
          'Edición durante la sincronización',
        );
        expect(
          await database.select(database.pendingSyncOpsTable).get(),
          isNotEmpty,
        );
      } finally {
        repository.dispose();
        await database.close();
      }
    },
  );
}
