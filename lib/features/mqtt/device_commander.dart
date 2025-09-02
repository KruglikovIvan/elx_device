import 'dart:convert';
import 'package:mqtt_client/mqtt_client.dart';
import '../../core/network/mqtt/mqtt_service.dart';
import 'mqtt_topics.dart';

class DeviceCommander {
  DeviceCommander(this._svc, this._ns);
  final MqttService _svc; final String _ns;

  Future<void> setRelay(String deviceId, bool on) async {
    if (!_svc.isConnected) return;
    final topic = MqttTopics.deviceCmd(_ns, deviceId);
    final payload = json.encode({
      "v": 1,
      "ts": DateTime.now().toUtc().toIso8601String(),
      "action": "set",
      "params": { "on": on }
    });
    await _svc.publish(topic, payload, qos: MqttQos.atLeastOnce, retain: false);
    // Confirmation - by device/{id}/state (DeviceStateApplier)
  }
}