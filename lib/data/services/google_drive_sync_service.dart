import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/use_cases/sync_merger.dart';
import 'windows_secret_protection_stub.dart'
    if (dart.library.ffi) 'windows_secret_protection_io.dart'
    as windows_secret_protection;

class LocalSecretStorage {
  LocalSecretStorage()
    : _androidStore = const FlutterSecretKeyValueStore(),
      _isAndroid = _usesSecureStorePlatform,
      _fileProvider = null;

  @visibleForTesting
  LocalSecretStorage.forTesting(
    this._androidStore,
    this._isAndroid,
    this._fileProvider,
  );

  static const _windowsDpapiHeader = <int>[
    0x52,
    0x4c,
    0x44,
    0x50,
    0x41,
    0x50,
    0x49,
    0x31,
  ];

  Future<File> get _file async {
    final provider = _fileProvider;
    if (provider != null) return provider();
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}readlog_secrets.json');
  }

  Future<Map<String, dynamic>> _readAll() async {
    final file = await _file;
    if (!await file.exists()) return {};
    final storedBytes = await file.readAsBytes();
    final clearBytes =
        Platform.isWindows && _startsWithWindowsDpapiHeader(storedBytes)
        ? _protectWithWindowsDpapi(
            Uint8List.sublistView(storedBytes, _windowsDpapiHeader.length),
            protect: false,
          )
        : storedBytes;
    final value = jsonDecode(utf8.decode(clearBytes));
    if (value is! Map<String, dynamic>) {
      throw const FormatException(
        'El almacén local de credenciales no es válido.',
      );
    }
    return value;
  }

  Future<String?> read({required String key}) async {
    if (_isAndroid()) {
      await _ensureAndroidMigration();
      return _androidStore.read(key: key);
    }
    return (await _readAll())[key]?.toString();
  }

  Future<void> write({required String key, required String value}) async {
    if (_isAndroid()) {
      await _ensureAndroidMigration();
      await _androidStore.write(key: key, value: value);
      return;
    }
    final values = await _readAll();
    values[key] = value;
    final file = await _file;
    await file.parent.create(recursive: true);
    final clearBytes = Uint8List.fromList(utf8.encode(jsonEncode(values)));
    final storedBytes = _encodeForStorage(clearBytes);
    await file.writeAsBytes(storedBytes, flush: true);
  }

  Future<void> delete({required String key}) async {
    if (_isAndroid()) {
      await _ensureAndroidMigration();
      await _androidStore.delete(key: key);
      return;
    }
    final values = await _readAll();
    values.remove(key);
    final file = await _file;
    if (values.isEmpty) {
      if (await file.exists()) await file.delete();
      return;
    }
    final clearBytes = Uint8List.fromList(utf8.encode(jsonEncode(values)));
    final storedBytes = _encodeForStorage(clearBytes);
    await file.writeAsBytes(storedBytes, flush: true);
  }

  Future<void> _ensureAndroidMigration() async {
    final migration = _androidMigration ??= _migrateAndroidFile();
    try {
      await migration;
    } catch (_) {
      _androidMigration = null;
      rethrow;
    }
  }

  Future<void> _migrateAndroidFile() async {
    final file = await _file;
    if (!await file.exists()) return;

    final legacyBytes = await file.readAsBytes();
    if (_startsWithWindowsDpapiHeader(legacyBytes)) {
      // Formato antiguo cifrado con DPAPI (causaba cierres en Windows). Se
      // descarta sin descifrar; hay que volver a conectar Google Drive.
      await file.delete();
      return;
    }
    final Object? value;
    try {
      value = jsonDecode(utf8.decode(legacyBytes));
    } on FormatException {
      // Archivo vacío o dañado (por ejemplo, tras un cierre inesperado).
      await file.delete();
      return;
    }
    if (value is! Map<String, dynamic>) {
      await file.delete();
      return;
    }
    for (final entry in value.entries) {
      final secret = entry.value;
      if (secret == null) continue;
      if (await _androidStore.read(key: entry.key) == null) {
        await _androidStore.write(key: entry.key, value: secret.toString());
      }
    }
    await file.delete();
  }

  Uint8List _encodeForStorage(Uint8List clearBytes) {
    if (!Platform.isWindows) return clearBytes;
    return Uint8List.fromList([
      ..._windowsDpapiHeader,
      ..._protectWithWindowsDpapi(clearBytes, protect: true),
    ]);
  }

  bool _startsWithWindowsDpapiHeader(Uint8List bytes) {
    if (bytes.length < _windowsDpapiHeader.length) return false;
    for (var index = 0; index < _windowsDpapiHeader.length; index++) {
      if (bytes[index] != _windowsDpapiHeader[index]) return false;
    }
    return true;
  }

  Uint8List _protectWithWindowsDpapi(Uint8List input, {required bool protect}) {
    return windows_secret_protection.protectWindowsData(
      input,
      protect: protect,
    );
  }

  final SecretKeyValueStore _androidStore;
  final bool Function() _isAndroid;
  final Future<File> Function()? _fileProvider;
  Future<void>? _androidMigration;

  /// Android y Windows guardan los secretos con `flutter_secure_storage`.
  static bool _usesSecureStorePlatform() =>
      Platform.isAndroid || Platform.isWindows;
}

abstract interface class SecretKeyValueStore {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String value});
  Future<void> delete({required String key});
}

class FlutterSecretKeyValueStore implements SecretKeyValueStore {
  const FlutterSecretKeyValueStore([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) : _storage = storage;

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

enum SyncConnectionState {
  disconnected('Desconectado'),
  connecting('Conectando...'),
  idle('Sincronizado'),
  syncing('Sincronizando...'),
  offlinePending('Pendiente sin conexión'),
  error('Error de sincronización');

  const SyncConnectionState(this.label);
  final String label;
}

class DriveSyncAccount {
  const DriveSyncAccount({required this.email, this.displayName});

  final String email;
  final String? displayName;
}

/// Imagen de libro (portada o lomo) almacenada como archivo en
/// `appDataFolder` de Drive. [kind] vale `'cover'` o `'spine'`.
class RemoteMediaFile {
  const RemoteMediaFile({
    required this.bookId,
    required this.kind,
    required this.fileId,
    required this.fileName,
    required this.extension,
    required this.modifiedTime,
    this.md5Checksum,
  });

  final String bookId;
  final String kind;
  final String fileId;
  final String fileName;
  final String extension;
  final DateTime modifiedTime;
  final String? md5Checksum;
}

/// Servicio de sincronización Local-First <-> Google Drive (`appDataFolder`).
///
/// Usa Google Drive REST API v3 directamente sobre HTTP para mantener el cliente
/// ligero, multiplataforma (Android/iOS + Windows Desktop) y fácil de probar.
class GoogleDriveSyncService {
  GoogleDriveSyncService({
    http.Client? client,
    LocalSecretStorage? secureStorage,
  }) : _client = client ?? http.Client(),
       _storage = secureStorage ?? LocalSecretStorage();

  static const driveScope = 'https://www.googleapis.com/auth/drive.appdata';
  static const snapshotFileName = 'readlog_snapshot_v1.json';
  static const deviceChangesPrefix = 'readlog_changes_';
  static const coverFilePrefix = 'readlog_cover_';
  static const spineFilePrefix = 'readlog_spine_';

  static String deviceSnapshotFileName(String deviceId) =>
      '$deviceChangesPrefix${base64Url.encode(utf8.encode(deviceId)).replaceAll('=', '')}.json';

  static String mediaFilePrefix(String kind) =>
      kind == 'spine' ? spineFilePrefix : coverFilePrefix;

  /// Nombre remoto de una imagen propia del libro (`kind`: `cover` o
  /// `spine`). Los identificadores de libro son UUID, así que el nombre es
  /// seguro en cualquier plataforma.
  static String mediaFileName(String kind, String bookId, String extension) {
    final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
        ? extension.toLowerCase()
        : '.img';
    return '${mediaFilePrefix(kind)}$bookId$safeExtension';
  }

  static const _kTokenKey = 'readlog_gdrive_access_token';
  static const _kRefreshTokenKey = 'readlog_gdrive_refresh_token';
  static const _kExpiryKey = 'readlog_gdrive_token_expiry';
  static const _kEmailKey = 'readlog_gdrive_email';
  static const _kDesktopClientIdKey = 'readlog_gdrive_desktop_client_id';
  static const _kDesktopClientSecretKey =
      'readlog_gdrive_desktop_client_secret';

  final http.Client _client;
  final LocalSecretStorage _storage;

  bool _googleSignInInitialized = false;

  /// ID de cliente OAuth de tipo «Aplicación web» (no es un secreto). Android
  /// lo necesita como `serverClientId`. Se puede sustituir al compilar con
  /// `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '403390797924-sv69q5ms7rg6qnu0tqmtpvl0npv6crrn.apps.googleusercontent.com',
  );

  Future<void> _ensureMobileInitialized() async {
    if (_googleSignInInitialized) return;
    await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
    _googleSignInInitialized = true;
  }

  Future<DriveSyncAccount?> getSavedAccount() async {
    final email = await _storage.read(key: _kEmailKey);
    if (email == null || email.isEmpty) return null;
    return DriveSyncAccount(email: email);
  }

  Future<void> saveDesktopOAuthCredentials({
    required String clientId,
    String? clientSecret,
  }) async {
    await _storage.write(key: _kDesktopClientIdKey, value: clientId.trim());
    if (clientSecret != null && clientSecret.trim().isNotEmpty) {
      await _storage.write(
        key: _kDesktopClientSecretKey,
        value: clientSecret.trim(),
      );
    }
  }

  Future<String?> getSavedDesktopClientId() =>
      _storage.read(key: _kDesktopClientIdKey);

  /// Plan B cuando Windows no tiene un navegador asociado a `https`: abre
  /// Chrome o Edge directamente desde sus rutas de instalación habituales.
  Future<bool> _openWithKnownWindowsBrowser(Uri uri) async {
    final env = Platform.environment;
    final bases = <String>[
      for (final key in ['ProgramFiles', 'ProgramFiles(x86)', 'LOCALAPPDATA'])
        if (env[key] case final value? when value.isNotEmpty) value,
    ];
    final candidates = <String>[
      for (final base in bases) ...[
        '$base\\Google\\Chrome\\Application\\chrome.exe',
        '$base\\Microsoft\\Edge\\Application\\msedge.exe',
      ],
    ];
    for (final path in candidates) {
      if (!await File(path).exists()) continue;
      try {
        await Process.start(path, [
          uri.toString(),
        ], mode: ProcessStartMode.detached);
        return true;
      } catch (_) {
        continue;
      }
    }
    return false;
  }

  Future<DriveSyncAccount> signIn({String? desktopClientIdOverride}) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      await _ensureMobileInitialized();
      final user = await GoogleSignIn.instance.authenticate(
        scopeHint: const [driveScope, 'email'],
      );
      final authz = await user.authorizationClient.authorizeScopes(const [
        driveScope,
      ]);
      await _storage.write(key: _kTokenKey, value: authz.accessToken);
      await _storage.write(key: _kEmailKey, value: user.email);
      await _storage.write(
        key: _kExpiryKey,
        value: DateTime.now()
            .toUtc()
            .add(const Duration(minutes: 50))
            .toIso8601String(),
      );
      return DriveSyncAccount(email: user.email, displayName: user.displayName);
    }

    // Flujo OAuth2 PKCE con loopback local para Windows / Desktop
    final clientId =
        desktopClientIdOverride ??
        await _storage.read(key: _kDesktopClientIdKey);
    if (clientId == null || clientId.trim().isEmpty) {
      throw StateError(
        'Configura primero el OAuth Client ID de Google Drive para escritorio en Configuración.',
      );
    }
    final clientSecret = await _storage.read(key: _kDesktopClientSecretKey);

    final verifier = _generateCodeVerifier();
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final redirectUri = 'http://127.0.0.1:${server.port}/oauth2callback';

    try {
      final authUri = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': clientId.trim(),
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'scope': '$driveScope email profile',
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
        'access_type': 'offline',
        'prompt': 'consent',
      });

      var launched = false;
      try {
        launched = await launchUrl(
          authUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {
        launched = false;
      }
      if (!launched && Platform.isWindows) {
        launched = await _openWithKnownWindowsBrowser(authUri);
      }
      if (!launched) {
        throw StateError('No se pudo abrir el navegador para iniciar sesión.');
      }

      final request = await server.first.timeout(const Duration(minutes: 3));
      final code = request.uri.queryParameters['code'];
      final err = request.uri.queryParameters['error'];

      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.html
        ..write(
          '<html><body style="font-family:sans-serif;text-align:center;padding:48px;">'
          '<h2>Readlog</h2>'
          '<p>${err == null ? "Autorización completada. Ya puedes volver a Readlog." : "Error: $err"}</p>'
          '</body></html>',
        );
      await request.response.close();

      if (err != null || code == null) {
        throw StateError('Autorización cancelada o fallida ($err).');
      }

      final tokenResp = await _client.post(
        Uri.https('oauth2.googleapis.com', '/token'),
        body: {
          'client_id': clientId.trim(),
          if (clientSecret != null && clientSecret.isNotEmpty)
            'client_secret': clientSecret,
          'code': code,
          'code_verifier': verifier,
          'grant_type': 'authorization_code',
          'redirect_uri': redirectUri,
        },
      );

      if (tokenResp.statusCode != 200) {
        throw StateError(
          'No se pudo obtener el token de acceso (${tokenResp.statusCode}).',
        );
      }

      final tokenData = jsonDecode(tokenResp.body) as Map<String, dynamic>;
      final accessToken = tokenData['access_token'] as String;
      final refreshToken = tokenData['refresh_token'] as String?;
      final expiresIn = (tokenData['expires_in'] as num?)?.toInt() ?? 3600;

      await _storage.write(key: _kTokenKey, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _kRefreshTokenKey, value: refreshToken);
      }
      await _storage.write(
        key: _kExpiryKey,
        value: DateTime.now()
            .toUtc()
            .add(Duration(seconds: expiresIn - 60))
            .toIso8601String(),
      );

      final userInfoResp = await _client.get(
        Uri.https('www.googleapis.com', '/oauth2/v2/userinfo'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      var email = 'Cuenta Google';
      String? name;
      if (userInfoResp.statusCode == 200) {
        final info = jsonDecode(userInfoResp.body) as Map<String, dynamic>;
        email = (info['email'] as String?) ?? email;
        name = info['name'] as String?;
      }
      await _storage.write(key: _kEmailKey, value: email);
      return DriveSyncAccount(email: email, displayName: name);
    } finally {
      await server.close(force: true);
    }
  }

  Future<void> signOut() async {
    await _storage.delete(key: _kTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
    await _storage.delete(key: _kExpiryKey);
    await _storage.delete(key: _kEmailKey);
    if (!kIsWeb &&
        (Platform.isAndroid || Platform.isIOS) &&
        _googleSignInInitialized) {
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<String?> _getValidAccessToken() async {
    final token = await _storage.read(key: _kTokenKey);
    final expiryRaw = await _storage.read(key: _kExpiryKey);
    if (token != null && expiryRaw != null) {
      final expiry = DateTime.tryParse(expiryRaw);
      if (expiry != null && DateTime.now().toUtc().isBefore(expiry)) {
        return token;
      }
    }

    // Intentar refresh en desktop
    final refreshToken = await _storage.read(key: _kRefreshTokenKey);
    final clientId = await _storage.read(key: _kDesktopClientIdKey);
    if (refreshToken != null && clientId != null && clientId.isNotEmpty) {
      final clientSecret = await _storage.read(key: _kDesktopClientSecretKey);
      final resp = await _client.post(
        Uri.https('oauth2.googleapis.com', '/token'),
        body: {
          'client_id': clientId,
          if (clientSecret != null && clientSecret.isNotEmpty)
            'client_secret': clientSecret,
          'refresh_token': refreshToken,
          'grant_type': 'refresh_token',
        },
      );
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final newToken = data['access_token'] as String;
        final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
        await _storage.write(key: _kTokenKey, value: newToken);
        await _storage.write(
          key: _kExpiryKey,
          value: DateTime.now()
              .toUtc()
              .add(Duration(seconds: expiresIn - 60))
              .toIso8601String(),
        );
        return newToken;
      }
    }

    // Intentar silencioso en móvil
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      await _ensureMobileInitialized();
      final user = await GoogleSignIn.instance
          .attemptLightweightAuthentication();
      if (user != null) {
        final authz = await user.authorizationClient.authorizationForScopes(
          const [driveScope],
        );
        if (authz != null) {
          await _storage.write(key: _kTokenKey, value: authz.accessToken);
          await _storage.write(
            key: _kExpiryKey,
            value: DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 50))
                .toIso8601String(),
          );
          return authz.accessToken;
        }
      }
    }

    return token;
  }

  Future<List<Map<String, dynamic>>> _listRemoteFiles(
    String accessToken, {
    required String query,
    String fields = 'nextPageToken,files(id,name,modifiedTime)',
  }) async {
    final files = <Map<String, dynamic>>[];
    String? pageToken;
    do {
      final queryParameters = <String, String>{
        'spaces': 'appDataFolder',
        'q': query,
        'fields': fields,
      };
      if (pageToken != null) queryParameters['pageToken'] = pageToken;
      final uri = Uri.https(
        'www.googleapis.com',
        '/drive/v3/files',
        queryParameters,
      );
      final resp = await _client.get(
        uri,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (resp.statusCode != 200) {
        throw HttpException('Drive list error: ${resp.statusCode}');
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      files.addAll(
        (data['files'] as List<dynamic>? ?? const []).map(
          (raw) => raw as Map<String, dynamic>,
        ),
      );
      pageToken = data['nextPageToken'] as String?;
    } while (pageToken != null);
    return files;
  }

  /// Busca un archivo propio por nombre dentro de `appDataFolder`.
  Future<String?> findRemoteSnapshotFileId(
    String accessToken, {
    String fileName = snapshotFileName,
  }) async {
    final files = await _listRemoteFiles(
      accessToken,
      query: "name = '$fileName' and trashed = false",
    );
    if (files.isEmpty) return null;
    return files.first['id'] as String?;
  }

  /// Descarga el snapshot remoto de Google Drive si existe.
  Future<SyncSnapshot?> pullRemoteSnapshot({String? tokenOverride}) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) return null;

    final fileId = await findRemoteSnapshotFileId(token);
    if (fileId == null) return null;

    final uri = Uri.https('www.googleapis.com', '/drive/v3/files/$fileId', {
      'alt': 'media',
    });
    final resp = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 200) {
      throw HttpException('Drive download error: ${resp.statusCode}');
    }
    final map = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    return SyncSnapshot.fromJson(map);
  }

  /// Descarga los archivos de cambios de todos los dispositivos y el snapshot legado.
  Future<List<SyncSnapshot>> pullRemoteDeviceSnapshots({
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) return [];

    final files = await _listRemoteFiles(
      token,
      query: "name contains '$deviceChangesPrefix' and trashed = false",
    );
    final legacyId = await findRemoteSnapshotFileId(token);
    if (legacyId != null) {
      files.add({'id': legacyId, 'name': snapshotFileName});
    }
    final snapshots = <SyncSnapshot>[];
    final seenFileIds = <String>{};
    for (final file in files) {
      final id = file['id'] as String?;
      if (id == null || !seenFileIds.add(id)) continue;
      snapshots.add(await _downloadSnapshot(id, token));
    }
    return snapshots;
  }

  Future<SyncSnapshot> _downloadSnapshot(String fileId, String token) async {
    final uri = Uri.https('www.googleapis.com', '/drive/v3/files/$fileId', {
      'alt': 'media',
    });
    final resp = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 200) {
      throw HttpException('Drive download error: ${resp.statusCode}');
    }
    final map = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    return SyncSnapshot.fromJson(map);
  }

  /// Mantiene la subida del snapshot compartido para compatibilidad con versiones previas.
  Future<void> pushSnapshot(
    SyncSnapshot snapshot, {
    String? tokenOverride,
  }) async {
    await _pushSnapshotNamed(
      snapshot,
      fileName: snapshotFileName,
      tokenOverride: tokenOverride,
    );
  }

  /// Crea o actualiza solo el archivo de cambios de este dispositivo.
  Future<void> pushDeviceSnapshot(
    SyncSnapshot snapshot, {
    String? tokenOverride,
  }) async {
    await _pushSnapshotNamed(
      snapshot,
      fileName: deviceSnapshotFileName(snapshot.deviceId),
      tokenOverride: tokenOverride,
    );
  }

  Future<void> _pushSnapshotNamed(
    SyncSnapshot snapshot, {
    required String fileName,
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) {
      throw StateError('No hay sesión activa de Google Drive.');
    }

    final existingId = await findRemoteSnapshotFileId(
      token,
      fileName: fileName,
    );
    final payloadBytes = utf8.encode(jsonEncode(snapshot.toJson()));

    if (existingId == null) {
      // Multipart upload para crear archivo en appDataFolder
      final boundary =
          'readlog_boundary_${DateTime.now().millisecondsSinceEpoch}';
      final metadata = jsonEncode({
        'name': fileName,
        'parents': ['appDataFolder'],
        'mimeType': 'application/json',
      });
      final body = <int>[
        ...utf8.encode(
          '--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$metadata\r\n',
        ),
        ...utf8.encode('--$boundary\r\nContent-Type: application/json\r\n\r\n'),
        ...payloadBytes,
        ...utf8.encode('\r\n--$boundary--'),
      ];
      final uri = Uri.https('www.googleapis.com', '/upload/drive/v3/files', {
        'uploadType': 'multipart',
      });
      final resp = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/related; boundary=$boundary',
        },
        body: body,
      );
      if (resp.statusCode != 200 && resp.statusCode != 201) {
        throw HttpException('Drive upload create error: ${resp.statusCode}');
      }
    } else {
      final uri = Uri.https(
        'www.googleapis.com',
        '/upload/drive/v3/files/$existingId',
        {'uploadType': 'media'},
      );
      final resp = await _client.patch(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: payloadBytes,
      );
      if (resp.statusCode != 200) {
        throw HttpException('Drive upload patch error: ${resp.statusCode}');
      }
    }
  }

  /// Lista las imágenes de libros (portadas y lomos) publicadas en
  /// `appDataFolder`.
  Future<List<RemoteMediaFile>> listRemoteMediaFiles({
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) return const [];

    final files = await _listRemoteFiles(
      token,
      query:
          "(name contains '$coverFilePrefix' or name contains '$spineFilePrefix') and trashed = false",
      fields: 'nextPageToken,files(id,name,modifiedTime,md5Checksum)',
    );
    final media = <RemoteMediaFile>[];
    for (final file in files) {
      final fileId = file['id'] as String?;
      final name = file['name'] as String? ?? '';
      if (fileId == null) continue;
      final kind = name.startsWith(spineFilePrefix)
          ? 'spine'
          : name.startsWith(coverFilePrefix)
          ? 'cover'
          : null;
      if (kind == null) continue;
      final rest = name.substring(mediaFilePrefix(kind).length);
      final dot = rest.lastIndexOf('.');
      if (dot <= 0) continue;
      media.add(
        RemoteMediaFile(
          bookId: rest.substring(0, dot),
          kind: kind,
          fileId: fileId,
          fileName: name,
          extension: rest.substring(dot),
          modifiedTime:
              DateTime.tryParse(file['modifiedTime'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
          md5Checksum: file['md5Checksum'] as String?,
        ),
      );
    }
    return media;
  }

  /// Sube o actualiza una imagen propia del libro (`kind`: `cover` o
  /// `spine`). Si existe una variante remota con otra extensión, se borra
  /// para mantener un solo archivo por libro y tipo. Devuelve el
  /// `md5Checksum` que Drive asigna, si lo informa.
  Future<String?> pushMediaFile({
    required String kind,
    required String bookId,
    required Uint8List bytes,
    required String extension,
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) {
      throw StateError('No hay sesión activa de Google Drive.');
    }
    final fileName = mediaFileName(kind, bookId, extension);
    final prefix = mediaFilePrefix(kind);
    final existing = await _listRemoteFiles(
      token,
      query: "name contains '$prefix$bookId' and trashed = false",
    );
    String? targetId;
    for (final file in existing) {
      final id = file['id'] as String?;
      if (id == null) continue;
      if (file['name'] == fileName) {
        targetId = id;
      } else {
        await _deleteRemoteFile(id, token);
      }
    }

    final mimeType = _mediaMimeType(fileName);
    if (targetId != null) {
      final uri = Uri.https(
        'www.googleapis.com',
        '/upload/drive/v3/files/$targetId',
        {'uploadType': 'media'},
      );
      final resp = await _client.patch(
        uri,
        headers: {'Authorization': 'Bearer $token', 'Content-Type': mimeType},
        body: bytes,
      );
      if (resp.statusCode != 200) {
        throw HttpException('Drive cover update error: ${resp.statusCode}');
      }
      return _md5ChecksumFrom(resp);
    }

    final boundary =
        'readlog_boundary_${DateTime.now().millisecondsSinceEpoch}';
    final metadata = jsonEncode({
      'name': fileName,
      'parents': ['appDataFolder'],
      'mimeType': mimeType,
    });
    final body = <int>[
      ...utf8.encode(
        '--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$metadata\r\n',
      ),
      ...utf8.encode('--$boundary\r\nContent-Type: $mimeType\r\n\r\n'),
      ...bytes,
      ...utf8.encode('\r\n--$boundary--'),
    ];
    final uri = Uri.https('www.googleapis.com', '/upload/drive/v3/files', {
      'uploadType': 'multipart',
    });
    final resp = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/related; boundary=$boundary',
      },
      body: body,
    );
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw HttpException('Drive cover upload error: ${resp.statusCode}');
    }
    return _md5ChecksumFrom(resp);
  }

  /// Descarga los bytes de un archivo de `appDataFolder` (imágenes propias).
  Future<Uint8List?> downloadRemoteFile(
    String fileId, {
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) return null;
    final uri = Uri.https('www.googleapis.com', '/drive/v3/files/$fileId', {
      'alt': 'media',
    });
    final resp = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 200) {
      throw HttpException('Drive download error: ${resp.statusCode}');
    }
    return resp.bodyBytes;
  }

  /// Borra un archivo de `appDataFolder`. Tolera que ya no exista.
  Future<void> deleteRemoteFile(String fileId, {String? tokenOverride}) async {
    final token = tokenOverride ?? await _getValidAccessToken();
    if (token == null) return;
    await _deleteRemoteFile(fileId, token);
  }

  Future<void> _deleteRemoteFile(String fileId, String token) async {
    final resp = await _client.delete(
      Uri.https('www.googleapis.com', '/drive/v3/files/$fileId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode != 204 &&
        resp.statusCode != 200 &&
        resp.statusCode != 404) {
      throw HttpException('Drive delete error: ${resp.statusCode}');
    }
  }

  static String _mediaMimeType(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot >= 0 ? fileName.substring(dot).toLowerCase() : '';
    return switch (extension) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      '.gif' => 'image/gif',
      '.bmp' => 'image/bmp',
      '.svg' => 'image/svg+xml',
      _ => 'image/jpeg',
    };
  }

  static String? _md5ChecksumFrom(http.Response resp) {
    try {
      final data = jsonDecode(resp.body);
      if (data is Map<String, dynamic>) {
        return data['md5Checksum'] as String?;
      }
    } on FormatException {
      // Respuesta no JSON: el checksum se retomará en el próximo listado.
    }
    return null;
  }

  /// Borra todos los archivos de Readlog en `appDataFolder`. Intenta borrar
  /// todos y, si alguno falla, lanza un error al final.
  Future<void> deleteAllUserFiles() async {
    final token = await _getValidAccessToken();
    if (token == null || token.isEmpty) {
      throw const HttpException(
        'Drive: sin sesión válida para borrar la copia',
      );
    }
    final files = await _listRemoteFiles(token, query: 'trashed = false');
    var failed = 0;
    for (final file in files) {
      final resp = await _client.delete(
        Uri.https('www.googleapis.com', '/drive/v3/files/${file['id']}'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (resp.statusCode != 204 &&
          resp.statusCode != 200 &&
          resp.statusCode != 404) {
        failed++;
      }
    }
    if (failed > 0) {
      throw HttpException('Drive: no se pudieron borrar $failed archivos');
    }
  }

  String _generateCodeVerifier() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final rand = Random.secure();
    return List.generate(64, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
