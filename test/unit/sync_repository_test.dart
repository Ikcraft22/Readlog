import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/data/services/google_drive_sync_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

class SimulatedRemoteMedia {
  const SimulatedRemoteMedia({
    required this.bookId,
    required this.kind,
    required this.bytes,
    required this.extension,
    required this.modifiedTime,
  });

  final String bookId;
  final String kind;
  final Uint8List bytes;
  final String extension;
  final DateTime modifiedTime;

  String get key => '$bookId:$kind';
  String get checksum => md5.convert(bytes).toString();
  String get fileId => '$kind-$bookId';
}

class SimulatedDriveService extends GoogleDriveSyncService {
  final List<SyncSnapshot> remoteSnapshots = [];
  final Map<String, SimulatedRemoteMedia> remoteMedia = {};
  var mediaPushCount = 0;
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

  @override
  Future<List<RemoteMediaFile>> listRemoteMediaFiles({
    String? tokenOverride,
  }) async => [
    for (final media in remoteMedia.values)
      RemoteMediaFile(
        bookId: media.bookId,
        kind: media.kind,
        fileId: media.fileId,
        fileName: GoogleDriveSyncService.mediaFileName(
          media.kind,
          media.bookId,
          media.extension,
        ),
        extension: media.extension,
        modifiedTime: media.modifiedTime,
        md5Checksum: media.checksum,
      ),
  ];

  @override
  Future<String?> pushMediaFile({
    required String kind,
    required String bookId,
    required Uint8List bytes,
    required String extension,
    String? tokenOverride,
  }) async {
    mediaPushCount++;
    remoteMedia['$bookId:$kind'] = SimulatedRemoteMedia(
      bookId: bookId,
      kind: kind,
      bytes: bytes,
      extension: extension,
      modifiedTime: DateTime.now().toUtc(),
    );
    return md5.convert(bytes).toString();
  }

  @override
  Future<Uint8List?> downloadRemoteFile(
    String fileId, {
    String? tokenOverride,
  }) async {
    for (final media in remoteMedia.values) {
      if (media.fileId == fileId) return media.bytes;
    }
    return null;
  }

  @override
  Future<void> deleteRemoteFile(String fileId, {String? tokenOverride}) async {
    remoteMedia.removeWhere((_, media) => media.fileId == fileId);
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
    SimulatedDriveService drive, {
    CoverStorageService? coverService,
  }) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(
      database: database,
      driveService: drive,
      coverService: coverService,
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

  group('imágenes en Drive', () {
    Future<Directory> makeCoversDir() =>
        Directory.systemTemp.createTemp('readlog_covers_test');

    Future<(AppDatabase, ReadlogRepository, Directory)> createCoverRepository(
      SimulatedDriveService drive,
    ) async {
      final coversDir = await makeCoversDir();
      final (database, repository) = await createRepository(
        drive,
        coverService: CoverStorageService(coversDirectory: coversDir),
      );
      return (database, repository, coversDir);
    }

    test('la portada personalizada se sube a Drive y no se repite', () async {
      final drive = SimulatedDriveService();
      final (database, repository, coversDir) = await createCoverRepository(
        drive,
      );
      final coverBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      final coverPath = p.join(coversDir.path, 'book-1_cover.png');
      await File(coverPath).writeAsBytes(coverBytes);

      try {
        await repository.upsertBook(
          makeBook().copyWith(
            coverUrl: 'https://example.com/auto.jpg',
            localCoverPath: coverPath,
          ),
          cacheCover: false,
        );
        await repository.connectGoogleDrive();

        expect(drive.mediaPushCount, 1);
        expect(drive.remoteMedia['book-1:cover']!.bytes, coverBytes);

        // Una segunda sincronización no vuelve a subir la misma portada.
        await repository.syncWithDrive();
        expect(drive.mediaPushCount, 1);
      } finally {
        repository.dispose();
        await database.close();
        await coversDir.delete(recursive: true);
      }
    });

    test('la portada de Drive tiene prioridad sobre la de coverUrl', () async {
      final drive = SimulatedDriveService();
      final (database, repository, coversDir) = await createCoverRepository(
        drive,
      );
      final remoteBytes = Uint8List.fromList([9, 8, 7, 6]);
      drive.remoteMedia['book-1:cover'] = SimulatedRemoteMedia(
        bookId: 'book-1',
        kind: 'cover',
        bytes: remoteBytes,
        extension: '.png',
        modifiedTime: timestamp,
      );
      drive.remoteSnapshots.add(
        SyncSnapshot(
          exportedAt: timestamp,
          deviceId: 'device-z',
          books: [
            makeBook().copyWith(
              coverUrl: 'https://example.com/auto.jpg',
              localCoverPath: '/nonexistent/foreign_cover.jpg',
            ),
          ],
        ),
      );

      try {
        await repository.connectGoogleDrive();

        final book = repository.books.single;
        final localPath = book.localCoverPath!;
        expect(localPath, isNot('/nonexistent/foreign_cover.jpg'));
        expect(File(localPath).existsSync(), isTrue);
        expect(await File(localPath).readAsBytes(), remoteBytes);
        expect(p.basename(localPath), endsWith('_cover.png'));
      } finally {
        repository.dispose();
        await database.close();
        await coversDir.delete(recursive: true);
      }
    });

    test('la portada cacheada de coverUrl no se sube a Drive', () async {
      final drive = SimulatedDriveService();
      final (database, repository, coversDir) = await createCoverRepository(
        drive,
      );
      const coverUrl = 'https://example.com/auto.jpg';
      final coverBytes = Uint8List.fromList([4, 5, 6]);
      final coverPath = p.join(
        coversDir.path,
        CoverStorageService.networkCoverFileName(coverUrl, 'book-1'),
      );
      await File(coverPath).writeAsBytes(coverBytes);

      try {
        await repository.upsertBook(
          makeBook().copyWith(coverUrl: coverUrl, localCoverPath: coverPath),
          cacheCover: false,
        );
        await repository.connectGoogleDrive();

        expect(drive.remoteMedia, isEmpty);
        expect(drive.mediaPushCount, 0);
      } finally {
        repository.dispose();
        await database.close();
        await coversDir.delete(recursive: true);
      }
    });

    test('el lomo fotográfico se sube a Drive', () async {
      final drive = SimulatedDriveService();
      final (database, repository, coversDir) = await createCoverRepository(
        drive,
      );
      final spineBytes = Uint8List.fromList([7, 7, 7]);
      final spinePath = p.join(coversDir.path, 'book-1_spine.jpg');
      await File(spinePath).writeAsBytes(spineBytes);

      try {
        await repository.upsertBook(
          makeBook().copyWith(localSpinePath: spinePath),
          cacheCover: false,
        );
        await repository.connectGoogleDrive();

        expect(drive.mediaPushCount, 1);
        expect(drive.remoteMedia['book-1:spine']!.bytes, spineBytes);
      } finally {
        repository.dispose();
        await database.close();
        await coversDir.delete(recursive: true);
      }
    });

    test('el lomo de Drive se descarga si falta en local', () async {
      final drive = SimulatedDriveService();
      final (database, repository, coversDir) = await createCoverRepository(
        drive,
      );
      final remoteBytes = Uint8List.fromList([2, 4, 6, 8]);
      drive.remoteMedia['book-1:spine'] = SimulatedRemoteMedia(
        bookId: 'book-1',
        kind: 'spine',
        bytes: remoteBytes,
        extension: '.jpg',
        modifiedTime: timestamp,
      );
      drive.remoteSnapshots.add(
        SyncSnapshot(
          exportedAt: timestamp,
          deviceId: 'device-z',
          books: [
            makeBook().copyWith(
              localSpinePath: '/nonexistent/foreign_spine.jpg',
            ),
          ],
        ),
      );

      try {
        await repository.connectGoogleDrive();

        final book = repository.books.single;
        final localPath = book.localSpinePath!;
        expect(localPath, isNot('/nonexistent/foreign_spine.jpg'));
        expect(File(localPath).existsSync(), isTrue);
        expect(await File(localPath).readAsBytes(), remoteBytes);
        expect(p.basename(localPath), endsWith('_spine.jpg'));
      } finally {
        repository.dispose();
        await database.close();
        await coversDir.delete(recursive: true);
      }
    });
  });
}
