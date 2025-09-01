import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DebugCredentialsStore {
  DebugCredentialsStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _kLogin = 'mqtt_username';
  static const _kPassword = 'mqtt_password';

  Future<void> save({required String login, required String password}) async {
    if (!kDebugMode) return;
    await _storage.write(key: _kLogin, value: login);
    await _storage.write(key: _kPassword, value: password);
  }

  Future<(String? login, String? password)> load() async {
    if (!kDebugMode) return (null, null);
    final login = await _storage.read(key: _kLogin);
    final pass = await _storage.read(key: _kPassword);
    return (login, pass);
  }

  Future<void> clear() async {
    await _storage.delete(key: _kLogin);
    await _storage.delete(key: _kPassword);
  }
}