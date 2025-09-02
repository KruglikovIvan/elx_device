import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:uuid/uuid.dart';
import 'package:objectbox/objectbox.dart';
import '../../core/network/mqtt/mqtt_service.dart';
import 'mqtt_topics.dart';
import 'package:elx_device/features/dashboard/data/models/pending_command_obx.dart';

class CmdResult { final bool ok; final String? error; const CmdResult._(this.ok,this.error);
const CmdResult.ok(): this._(true, null); const CmdResult.err(String error): this._(false, error); }

class MqttConfigApi {
  MqttConfigApi(this._svc, this._ns, this._store, Stream<String> controllers$, Stream<String> widgets$)
      : _controllers$ = controllers$, _widgets$ = widgets$;

  final MqttService _svc; final String _ns; final Store _store;
  final Stream<String> _controllers$; final Stream<String> _widgets$;
  final _uuid = const Uuid();
  final _rnd = Random.secure();

  Future<CmdResult> addRelay({required String name, required int port, bool inversion = false}) async {
    final cmdId = _uuid.v4();
    final payload = {
      "v": 1, "cmdId": cmdId, "ts": DateTime.now().toUtc().toIso8601String(),
      "op": "device.add", "payload": {"kind": "relay", "name": name, "port": port, "inversion": inversion}
    };
    return _publishWithQueue(cmdId: cmdId, topic: MqttTopics.cfgReq(_ns), payload: payload, expect: (ctrlJson) {
      try {
        final c = json.decode(ctrlJson) as Map<String, dynamic>;
        final list = (c['SmartBoxControllerList'] as List).cast<Map<String, dynamic>>();
        if (list.isEmpty) return false;
        final ctrl = list.first;
        final relays = (ctrl['RelayDeviceList'] as List? ?? const []).cast<Map<String, dynamic>>();
        return relays.any((r) => (r['Name'] == name) && (r['Port'] == port));
      } catch (_) { return false; }
    }, watchWidgets: false);
  }

  Future<CmdResult> updateDeviceName({required String deviceId, required String newName}) async {
    final cmdId = _uuid.v4();
    final payload = {"v":1,"cmdId":cmdId,"ts":DateTime.now().toUtc().toIso8601String(),
      "op":"device.update","payload":{"id":deviceId,"name":newName}};
    return _publishWithQueue(cmdId: cmdId, topic: MqttTopics.cfgReq(_ns), payload: payload, expect: (ctrlJson) {
      try {
        final c = json.decode(ctrlJson) as Map<String, dynamic>;
        final list = (c['SmartBoxControllerList'] as List).cast<Map<String, dynamic>>();
        if (list.isEmpty) return false;
        final ctrl = list.first;
        bool okRelays   = ((ctrl['RelayDeviceList'] as List? ?? const [])).cast<Map<String,dynamic>>()
            .any((r) => r['Id'] == deviceId && r['Name'] == newName);
        bool okDiscrete = ((ctrl['DiscreteDeviceList'] as List? ?? const [])).cast<Map<String,dynamic>>()
            .any((d) => d['Id'] == deviceId && d['Name'] == newName);
        return okRelays || okDiscrete;
      } catch (_) { return false; }
    }, watchWidgets: false);
  }

  Future<CmdResult> removeDevice({required String deviceId}) async {
    final cmdId = _uuid.v4();
    final payload = {"v":1,"cmdId":cmdId,"ts":DateTime.now().toUtc().toIso8601String(),
      "op":"device.remove","payload":{"id":deviceId}};
    return _publishWithQueue(cmdId: cmdId, topic: MqttTopics.cfgReq(_ns), payload: payload, expect: (ctrlJson) {
      try {
        final c = json.decode(ctrlJson) as Map<String, dynamic>;
        final list = (c['SmartBoxControllerList'] as List).cast<Map<String, dynamic>>();
        if (list.isEmpty) return false;
        final ctrl = list.first;
        bool exists = ((ctrl['RelayDeviceList'] as List? ?? const [])).cast<Map<String,dynamic>>()
            .any((r) => r['Id'] == deviceId);
        exists |= ((ctrl['DiscreteDeviceList'] as List? ?? const [])).cast<Map<String,dynamic>>()
            .any((d) => d['Id'] == deviceId);
        return !exists;
      } catch (_) { return false; }
    }, watchWidgets: false);
  }

  // ===== internal queue/waiting =====

  Future<CmdResult> _publishWithQueue({
    required String cmdId,
    required String topic,
    required Map<String, dynamic> payload,
    required bool Function(String snapJson) expect,
    required bool watchWidgets,
    int maxAttempts = 4,
  }) async {
    final box = _store.box<PendingCommandObx>();
    PendingCommandObx rec = PendingCommandObx(
      cmdId: cmdId,
      deviceId: (payload['payload'] as Map)['id']?.toString() ?? '',
      topic: topic,
      payloadJson: json.encode(payload),
      qos: 1,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    rec.id = box.put(rec);

    final snap$ = watchWidgets ? _widgets$ : _controllers$;
    int attempt = 0;
    while (attempt < maxAttempts) {
      attempt++;
      // publish
      rec.statusIndex = CmdStatus.sent.index;
      rec.sentAt = DateTime.now().millisecondsSinceEpoch;
      rec.attempts = attempt;
      box.put(rec);

      await _svc.publish(topic, rec.payloadJson, qos: MqttQos.atLeastOnce, retain: false);

      final completer = Completer<CmdResult>();
      final sub = snap$.listen((j) {
        if (expect(j) && !completer.isCompleted) completer.complete(const CmdResult.ok());
      });

      // snapshot waiting timeout
      final res = await completer.future
          .timeout(Duration(milliseconds: 1500 * attempt), onTimeout: () => const CmdResult.err('timeout'));

      await sub.cancel();

      if (res.ok) {
        rec.statusIndex = CmdStatus.ackOk.index;
        rec.completedAt = DateTime.now().millisecondsSinceEpoch;
        box.put(rec);
        return res;
      }

      // backoff + jitter
      final backoff = (1000 * (1 << (attempt - 1))).clamp(1000, 8000);
      rec.statusIndex = CmdStatus.timeout.index;
      rec.backoffMs = backoff + _rnd.nextInt(400);
      box.put(rec);
      await Future.delayed(Duration(milliseconds: rec.backoffMs));
    }

    rec.statusIndex = CmdStatus.ackErr.index;
    rec.error = 'no_snapshot';
    rec.completedAt = DateTime.now().millisecondsSinceEpoch;
    box.put(rec);
    return const CmdResult.err('no_snapshot');
  }
}