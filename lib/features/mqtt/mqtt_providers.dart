import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/mqtt/mqtt_service.dart';
import '../dashboard/data/models/device_obx.dart';
import 'mqtt_repo.dart';

final mqttNamespaceProvider = Provider<String>((_) => 'ELX000320');

final mqttServiceProvider = Provider<MqttService>((ref) {
  final svc = MqttService(
    'reg.mymqtt.ru',
    port: 8883,
    clientId: 'elx_mobile_${DateTime.now().millisecondsSinceEpoch}',
    username: 'ELX000320',
    password: '46F2sjh7jxf74f',
    secure: true,
  );
  ref.onDispose(svc.disconnect);
  return svc;
});

final mqttRepoProvider = Provider<MqttRepo>((ref) {
  final svc = ref.read(mqttServiceProvider);
  final ns  = ref.read(mqttNamespaceProvider);
  final repo = MqttRepo(svc, ns);
  repo.start();
  ref.onDispose(repo.dispose);
  return repo;
});

final dashboardDevicesProvider = StreamProvider<List<DeviceObx>>((ref) {
  return ref.read(mqttRepoProvider).devices;
});