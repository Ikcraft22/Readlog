import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/data/services/import_export_service.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/models/reading_activity.dart';
import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/domain/use_cases/sync_merger.dart';

void main() {
  test('complete ZIP restores all entities and assets idempotently', () async {
    final temp = await Directory.systemTemp.createTemp('readlog-backup-');
    final sourceCover = File('${temp.path}${Platform.pathSeparator}cover.jpg');
    final sourceSpine = File('${temp.path}${Platform.pathSeparator}spine.png');
    await sourceCover.writeAsBytes([1, 2, 3, 4]);
    await sourceSpine.writeAsBytes([5, 6, 7, 8]);

    final sourceDatabase = AppDatabase(NativeDatabase.memory());
    final sourceRepository = ReadlogRepository(
      database: sourceDatabase,
      coverService: CoverStorageService(
        coversDirectory: Directory(
          '${temp.path}${Platform.pathSeparator}source-covers',
        ),
      ),
    );
    AppDatabase? destinationDatabase;
    ReadlogRepository? destinationRepository;
    var sourceClosed = false;

    try {
      final baseline = await sourceRepository.buildSnapshot();
      final now = DateTime.utc(2025, 3, 1, 12);
      final book = Book(
        id: 'book-backup',
        title: 'Libro de respaldo',
        authors: const ['Autora'],
        shelfId: 'shelf_reading',
        localCoverPath: sourceCover.path,
        localSpinePath: sourceSpine.path,
        seriesId: 'series-backup',
        seriesName: 'Serie',
        genres: const ['Ficción'],
        tags: const ['favorito'],
        createdAt: now,
        updatedAt: now,
      );
      final sourceSnapshot = SyncSnapshot(
        exportedAt: now,
        deviceId: 'source-device',
        profile: const UserProfile(
          displayName: 'Lector de prueba',
          username: '@test',
          bio: 'Perfil exportado',
        ),
        settings: const AppSettings().copyWith(googleBooksApiKey: 'optional'),
        shelves: [
          ...baseline.shelves,
          Shelf(
            id: 'shelf-custom',
            name: 'Favoritos',
            slug: ShelfSlug.custom,
            updatedAt: now,
          ),
        ],
        books: [book],
        bookReads: [
          BookRead(
            id: 'read-backup',
            bookId: book.id,
            readNumber: 1,
            status: 'reading',
            startedAt: now,
            updatedAt: now,
          ),
        ],
        sessions: [
          ReadingSession(
            id: 'session-backup',
            bookId: book.id,
            bookReadId: 'read-backup',
            startedAt: now,
            endedAt: now.add(const Duration(minutes: 25)),
            durationMinutes: 25,
            pagesRead: 12,
            note: 'Sesión recuperable',
            updatedAt: now,
          ),
        ],
        quotes: [
          QuoteNote(
            id: 'quote-backup',
            bookId: book.id,
            content: 'Una cita',
            pageNumber: 12,
            kind: QuoteNoteKind.quote,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        purchases: [
          PurchaseRecord(
            id: 'purchase-backup',
            bookId: book.id,
            kind: PurchaseKind.gift,
            price: 12.5,
            currency: 'EUR',
            date: now,
            notes: 'Regalo',
            updatedAt: now,
          ),
        ],
        decorations: [
          ShelfDecoration(
            id: 'decoration-backup',
            shelfId: 'shelf_reading',
            category: 'plant',
            itemKey: 'fern',
            positionFraction: 0.4,
            scale: 1.2,
            updatedAt: now,
          ),
        ],
        goals: [
          ReadingGoal(
            id: 'goal-backup',
            title: 'Meta',
            startDate: DateTime.utc(2025),
            endDate: DateTime.utc(2025, 12, 31),
            targetAmount: 10,
            selectedBookIds: [book.id],
            createdAt: now,
            updatedAt: now,
          ),
        ],
        series: [
          BookSeries(
            id: 'series-backup',
            name: 'Serie',
            description: 'Descripción',
            updatedAt: now,
          ),
        ],
        genres: [
          ...baseline.genres,
          CatalogGenreEntry(
            id: 'genre-custom',
            name: 'Ficción personalizada',
            sortOrder: 100,
            updatedAt: now,
          ),
        ],
        tags: [
          CatalogTagEntry(
            id: 'tag-custom',
            name: 'favorito',
            colorHex: 0xFF123456,
            updatedAt: now,
          ),
        ],
      );
      await sourceRepository.applyMergedSnapshot(sourceSnapshot);
      await sourceRepository.reloadAll();
      final exportedSnapshot = await sourceRepository.buildSnapshot();
      final zip = ImportExportService.exportZip(
        snapshot: exportedSnapshot,
        mediaAssets: [
          BackupMediaAsset(
            bookId: book.id,
            kind: 'cover',
            extension: '.jpg',
            bytes: await sourceCover.readAsBytes(),
          ),
          BackupMediaAsset(
            bookId: book.id,
            kind: 'spine',
            extension: '.png',
            bytes: await sourceSpine.readAsBytes(),
          ),
        ],
      );
      final imported = ImportExportService.parseImportFile(
        fileName: 'readlog_export.zip',
        bytes: zip,
        existingBooks: const [],
        shelves: const [],
      );
      final backup = imported.backupSnapshot!;

      await sourceDatabase.close();
      sourceClosed = true;
      destinationDatabase = AppDatabase(NativeDatabase.memory());
      destinationRepository = ReadlogRepository(
        database: destinationDatabase,
        coverService: CoverStorageService(
          coversDirectory: Directory(
            '${temp.path}${Platform.pathSeparator}restored-covers',
          ),
        ),
      );
      await destinationRepository.importBackup(
        snapshot: backup,
        mediaAssets: imported.mediaAssets,
      );
      await destinationRepository.importBackup(
        snapshot: backup,
        mediaAssets: imported.mediaAssets,
      );
      final restored = await destinationRepository.buildSnapshot();

      Map<String, dynamic> bookWithoutLocalPaths(Book item) => item
          .copyWith(clearLocalCoverPath: true, clearLocalSpinePath: true)
          .toJson();

      expect(
        restored.shelves.map((item) => item.toJson()),
        exportedSnapshot.shelves.map((item) => item.toJson()),
      );
      expect(restored.books, hasLength(exportedSnapshot.books.length));
      expect(
        restored.books.map(bookWithoutLocalPaths),
        exportedSnapshot.books.map(bookWithoutLocalPaths),
      );
      expect(
        restored.bookReads.map((item) => item.toJson()),
        exportedSnapshot.bookReads.map((item) => item.toJson()),
      );
      expect(
        restored.sessions.map((item) => item.toJson()),
        exportedSnapshot.sessions.map((item) => item.toJson()),
      );
      expect(
        restored.quotes.map((item) => item.toJson()),
        exportedSnapshot.quotes.map((item) => item.toJson()),
      );
      expect(
        restored.purchases.map((item) => item.toJson()),
        exportedSnapshot.purchases.map((item) => item.toJson()),
      );
      expect(
        restored.decorations.map((item) => item.toJson()),
        exportedSnapshot.decorations.map((item) => item.toJson()),
      );
      expect(
        restored.goals.map((item) => item.toJson()),
        exportedSnapshot.goals.map((item) => item.toJson()),
      );
      expect(
        restored.series.map((item) => item.toJson()),
        exportedSnapshot.series.map((item) => item.toJson()),
      );
      expect(
        restored.genres.map((item) => item.toJson()),
        exportedSnapshot.genres.map((item) => item.toJson()),
      );
      expect(
        restored.tags.map((item) => item.toJson()),
        exportedSnapshot.tags.map((item) => item.toJson()),
      );
      expect(restored.profile?.toJson(), exportedSnapshot.profile?.toJson());
      expect(restored.settings?.toJson(), exportedSnapshot.settings?.toJson());
      expect(
        await File(restored.books.single.localCoverPath!).readAsBytes(),
        await sourceCover.readAsBytes(),
      );
      expect(
        await File(restored.books.single.localSpinePath!).readAsBytes(),
        await sourceSpine.readAsBytes(),
      );
    } finally {
      if (!sourceClosed) await sourceDatabase.close();
      await destinationDatabase?.close();
      await temp.delete(recursive: true);
    }
  });
}
