import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/services/google_drive_sync_service.dart';

class MemorySecretStore implements SecretKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

void main() {
  test(
    'migrates legacy Android secrets and deletes the plaintext file',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'readlog-secure-storage-',
      );
      final legacyFile = File(
        '${directory.path}${Platform.pathSeparator}readlog_secrets.json',
      );
      await legacyFile.writeAsString(
        jsonEncode({
          'readlog_gdrive_access_token': 'legacy-access-token',
          'readlog_gdrive_refresh_token': 'legacy-refresh-token',
          'readlog_gdrive_email': 'old@example.test',
        }),
      );
      final secureStore = MemorySecretStore()
        ..values['readlog_gdrive_email'] = 'new@example.test';
      final storage = LocalSecretStorage.forTesting(
        secureStore,
        () => true,
        () async => legacyFile,
      );

      try {
        expect(
          await storage.read(key: 'readlog_gdrive_access_token'),
          'legacy-access-token',
        );
        expect(
          await storage.read(key: 'readlog_gdrive_refresh_token'),
          'legacy-refresh-token',
        );
        expect(
          await storage.read(key: 'readlog_gdrive_email'),
          'new@example.test',
        );
        expect(await legacyFile.exists(), isFalse);
        expect(secureStore.values, {
          'readlog_gdrive_access_token': 'legacy-access-token',
          'readlog_gdrive_refresh_token': 'legacy-refresh-token',
          'readlog_gdrive_email': 'new@example.test',
        });

        await storage.write(key: 'new-secret', value: 'secure-only');
        expect(await legacyFile.exists(), isFalse);
        expect(await storage.read(key: 'new-secret'), 'secure-only');
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );
}
