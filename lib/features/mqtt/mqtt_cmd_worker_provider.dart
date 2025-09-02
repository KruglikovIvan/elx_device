import 'dart:async';
import 'package:elx_device/features/dashboard/data/models/pending_command_obx.dart';
import 'package:elx_device/features/dashboard/presentation/state/obx_providers.dart';
import 'package:elx_device/objectbox.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'mqtt_providers.dart';

final mqttCmdWorkerProvider = Provider<void>((ref) {
  final store = ref.read(storeProvider);
  final svcAsync = ref.watch(mqttServiceProvider);
  Timer? t;

  void tick() async {
    final svc = svcAsync.asData?.value;
    if (svc == null || !svc.isConnected) return;

    final box = store.box<PendingCommandObx>();
    // take one “oldest” one for repeat
    final q = box.query(
        PendingCommandObx_.statusIndex.oneOf([CmdStatus.pending.index, CmdStatus.timeout.index]) &
        PendingCommandObx_.attempts.lessThan(5)
    ).order(PendingCommandObx_.createdAt).build();

    final rec = q.findFirst(); q.close();
    if (rec == null) return;

    await svc.publish(rec.topic, rec.payloadJson, qos: MqttQos.atLeastOnce, retain: false);
    rec.statusIndex = CmdStatus.sent.index;
    rec.sentAt = DateTime.now().millisecondsSinceEpoch;
    rec.attempts += 1;
    box.put(rec);
  }

  t = Timer.periodic(const Duration(seconds: 2), (_) => tick());
  ref.onDispose(() => t?.cancel());
});