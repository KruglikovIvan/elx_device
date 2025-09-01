import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../../core/network/mqtt/mqtt_service.dart';
import '../dashboard/data/models/device_obx.dart';

class MqttRepo {
  MqttRepo(this._svc, this._ns);
  final MqttService _svc;
  final String _ns;

  StreamSubscription<MqttUpdate>? _sub;

  final _devicesCtrl = StreamController<List<DeviceObx>>.broadcast();
  Stream<List<DeviceObx>> get devices => _devicesCtrl.stream;

  bool _started = false;

  Future<void> start() async {
    await _svc.connect();
    if (!_svc.isConnected) {
      debugPrint('[MQTT][repo] not connected, will not subscribe now');
      return;
    }
    // На время дебага можно и на '#' — посмотреть, что течёт
    await _svc.subscribe('$_ns/v1/client/controllers');
    await _svc.subscribe('$_ns/v1/client/widgets');

    _sub = _svc.updates.listen(_onUpdate, onError: (e, st) {
      debugPrint('[MQTT][repo] stream error: $e\n$st');
    });
  }

  void _onUpdate(MqttUpdate u) {
    debugPrint('[MQTT][repo] ${u.topic}: ${u.payloadAsString}');
    // TODO: парс и прокидка в Stream/Providers
  }

  void dispose() => _sub?.cancel();
}