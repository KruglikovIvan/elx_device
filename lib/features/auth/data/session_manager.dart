import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionManager {
  SessionManager(this._storage);
  final FlutterSecureStorage _storage;

  static const _kToken = 'token';

  AndroidOptions get _a => const AndroidOptions(encryptedSharedPreferences: true);
  IOSOptions get _i => const IOSOptions(accessibility: KeychainAccessibility.first_unlock);

  Future<void> saveAuth({required bool authed, String? token}) async {
    if (authed && (token != null && token.isNotEmpty)) {
      await _storage.write(key: _kToken, value: token, aOptions: _a, iOptions: _i);
    } else {
      await clear();
    }
  }

  Future<bool> isAuthed() async => (await getToken()) != null;

  Future<String?> getToken() async =>
      await _storage.read(key: _kToken, aOptions: _a, iOptions: _i);

  Future<void> clear() async {
    await _storage.delete(key: _kToken, aOptions: _a, iOptions: _i);
  }
}