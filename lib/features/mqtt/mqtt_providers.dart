import 'package:elx_device/core/config/build_env.dart';
import 'package:elx_device/core/security/secure_credentials_store.dart';
import 'package:elx_device/features/auth/presentation/providers/auth_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/obx_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/mqtt/mqtt_service.dart';
import 'config_api.dart';
import 'mqtt_repo.dart';

final mqttNamespaceProvider = Provider<String>((_) => BuildEnv.mqttNamespace);

final secureStoreProvider = Provider<SecureCredentialsStore>((_) => SecureCredentialsStore());

final mqttClientIdProvider = FutureProvider<String>((ref) async {
  final store = ref.read(secureStoreProvider);
  return store.getOrCreateStableClientId(prefix: 'elx_mobile_');
});

final mqttCredentialsProvider = FutureProvider<MqttCredentials>((ref) async {
  final store = ref.read(secureStoreProvider);
  for (var i = 0; i < 15; i++) {
    final creds = await store.read();
    if (creds != null) return creds;
    await Future.delayed(const Duration(milliseconds: 200));
  }
  throw StateError('MQTT credentials not configured');
});

final mqttServiceProvider = FutureProvider<MqttService>((ref) async {
  final authed = ref.watch(isAuthedProvider);
  if (!authed) {
    await ref.watch(authTokenProvider.future);
  }

  final clientId = await ref.watch(mqttClientIdProvider.future);
  final creds = await ref.watch(mqttCredentialsProvider.future);
  final ns = ref.read(mqttNamespaceProvider);

  final svc = MqttService(
    BuildEnv.mqttHost,
    port: BuildEnv.mqttPort,
    clientId: clientId,
    namespace: ns,
    username: creds.username,
    password: creds.password,
    secure: BuildEnv.mqttSecure,
  );
  ref.onDispose(() => svc.disconnect());
  return svc;
});

final mqttRepoProvider = FutureProvider<MqttRepo>((ref) async {
  final svc  = await ref.watch(mqttServiceProvider.future);
  final ns   = ref.read(mqttNamespaceProvider);
  final store= ref.read(storeProvider);
  final repo = MqttRepo(svc, ns, store: store);
  await repo.start();
  ref.onDispose(repo.dispose);
  return repo;
});

final mqttConfigApiProvider = FutureProvider<MqttConfigApi>((ref) async {
  final repo  = await ref.watch(mqttRepoProvider.future);
  final svc   = await ref.watch(mqttServiceProvider.future);
  final ns    = ref.read(mqttNamespaceProvider);
  final api   = MqttConfigApi(svc, ns, ref.read(storeProvider), repo.controllersJson$, repo.widgetsJson$);
  return api;
});