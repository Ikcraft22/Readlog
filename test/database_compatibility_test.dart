import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';

void main() {
  test(
    'an existing Drift database reopens and retains its seeded rows',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-database-compatibility-',
      );
      final databaseFile = File(
        '${directory.path}${Platform.pathSeparator}readlog.sqlite',
      );

      final originalDatabase = AppDatabase(NativeDatabase(databaseFile));
      try {
        final originalShelves = await originalDatabase
            .select(originalDatabase.shelvesTable)
            .get();
        expect(originalShelves, isNotEmpty);
        expect(
          originalShelves.any((shelf) => shelf.id == 'shelf_reading'),
          isTrue,
        );
      } finally {
        await originalDatabase.close();
      }

      final reopenedDatabase = AppDatabase(NativeDatabase(databaseFile));
      try {
        final reopenedShelves = await reopenedDatabase
            .select(reopenedDatabase.shelvesTable)
            .get();
        expect(reopenedShelves, hasLength(5));
        expect(
          reopenedShelves
              .singleWhere((shelf) => shelf.id == 'shelf_reading')
              .name,
          'Leyendo',
        );
      } finally {
        await reopenedDatabase.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
