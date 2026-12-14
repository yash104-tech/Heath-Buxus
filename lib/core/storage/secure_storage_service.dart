import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper over [FlutterSecureStorage] so the rest of the app never
/// imports the plugin directly. Used for tokens and other small secrets
/// only — never for bulk health data (that belongs in the encrypted
/// local database, see core/storage/app_database.dart).
class SecureStorageService {
  SecureStorageService._(this._storage);

  factory SecureStorageService() => SecureStorageService._(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'hb_access_token';
  static const _refreshTokenKey = 'hb_refresh_token';
  static const _clientIdKey = 'hb_client_id';

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String clientId,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
      _storage.write(key: _clientIdKey, value: clientId),
    ]);
  }

  Future<String?> get accessToken => _storage.read(key: _accessTokenKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshTokenKey);
  Future<String?> get clientId => _storage.read(key: _clientIdKey);

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _clientIdKey),
    ]);
  }
}
