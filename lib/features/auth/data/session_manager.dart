import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionManager {
  SessionManager(this._storage);
  final FlutterSecureStorage _storage;

  static const _kAuthed = 'authed';
  static const _kToken = 'token';

  Future<void> saveAuth({required bool authed, String? token}) async {
    await _storage.write(key: _kAuthed, value: authed ? '1' : '0');
    if (token != null) {
      await _storage.write(key: _kToken, value: token);
    }
  }

  Future<bool> isAuthed() async =>
      (await _storage.read(key: _kAuthed)) == '1';

  Future<String?> getToken() async =>
      await _storage.read(key: _kToken);

  Future<void> clear() async {
    await _storage.delete(key: _kAuthed);
    await _storage.delete(key: _kToken);
  }
}