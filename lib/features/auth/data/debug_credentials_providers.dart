import 'package:elx_device/features/auth/data/debug_credentials_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final debugCredentialsStoreProvider = Provider<DebugCredentialsStore>((_) {
  const storage = FlutterSecureStorage();
  return DebugCredentialsStore(storage);
});