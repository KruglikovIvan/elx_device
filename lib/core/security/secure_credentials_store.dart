import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MqttCredentials {
  final String username;
  final String password;
  const MqttCredentials({required this.username, required this.password});
}

class SecureCredentialsStore {
  static const _kUser = 'mqtt_username';
  static const _kPass = 'mqtt_password';
  static const _kClientId = 'mqtt_client_id';

  final FlutterSecureStorage _storage;
  SecureCredentialsStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<MqttCredentials?> read() async {
    final u = await _storage.read(key: _kUser, aOptions: _androidOpts(), iOptions: _iosOpts());
    final p = await _storage.read(key: _kPass, aOptions: _androidOpts(), iOptions: _iosOpts());
    debugPrint('[MQTT][creds][read] user=${u?.isNotEmpty == true ? u : "null"} pass=${p?.isNotEmpty == true ? "***" : "null"}');
    if (u == null || p == null || u.isEmpty || p.isEmpty) return null;
    return MqttCredentials(username: u, password: p);
  }

  Future<void> write(MqttCredentials creds) async {
    await _storage.write(key: _kUser, value: creds.username, aOptions: _androidOpts(), iOptions: _iosOpts());
    await _storage.write(key: _kPass, value: creds.password, aOptions: _androidOpts(), iOptions: _iosOpts());
  }
  
  Future<String> getOrCreateStableClientId({String prefix = 'elx_mobile_'}) async {
    final existing = await _storage.read(key: _kClientId);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = '$prefix${_randId(22)}';
    await _storage.write(key: _kClientId, value: id, aOptions: _androidOpts(), iOptions: _iosOpts());
    return id;
  }

  Future<void> clear() async {
    await _storage.delete(key: _kUser);
    await _storage.delete(key: _kPass);
    await _storage.delete(key: _kClientId);
  }

  String _randId(int len) {
    const alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_';
    final rnd = Random.secure();
    return List.generate(len, (_) => alphabet[rnd.nextInt(alphabet.length)]).join();
  }

  AndroidOptions _androidOpts() => const AndroidOptions(encryptedSharedPreferences: true);
  IOSOptions _iosOpts() => const IOSOptions(accessibility: KeychainAccessibility.first_unlock);
}