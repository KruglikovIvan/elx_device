import 'dart:async';
import 'package:elx_device/features/mqtt/mqtt_topics.dart';
import 'package:elx_device/features/mqtt/state/device_state_applier.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/mqtt/mqtt_service.dart';
import '../../objectbox.g.dart';
import '../dashboard/data/repositories/device_persistence.dart';
import 'dto_to_device.dart';

class MqttRepo {
  MqttRepo(this._svc, this._ns, {required Store store})
      : _persist = DevicePersistence(store),
        _store = store;

  final MqttService _svc;
  final String _ns;
  final DevicePersistence _persist;
  final Store _store;

  StreamSubscription<MqttUpdate>? _sub;

  final _controllersCtrl = StreamController<String>.broadcast();
  final _widgetsCtrl     = StreamController<String>.broadcast();
  Stream<String> get controllersJson$ => _controllersCtrl.stream;
  Stream<String> get widgetsJson$     => _widgetsCtrl.stream;

  String? _lastControllersJson;
  String? _lastWidgetsJson;

  Timer? _debounce;

  Future<void> start() async {
    await _svc.connectWithRetry();
    if (!_svc.isConnected) {
      debugPrint('[MQTT][repo] not connected, skip subscribe');
      return;
    }
    await _svc.subscribe(MqttTopics.cfgControllers(_ns));
    await _svc.subscribe(MqttTopics.widgets(_ns));
    await _svc.subscribe(MqttTopics.deviceStateAll(_ns));

    _sub = _svc.updates.listen(_onUpdate, onError: (e, st) {
      debugPrint('[MQTT][repo] stream error: $e\n$st');
    });
  }

  void _onUpdate(MqttUpdate u) {
    if (u.topic == MqttTopics.cfgControllers(_ns)) {
      _lastControllersJson = u.payloadAsString;
      _controllersCtrl.add(_lastControllersJson!);
      _scheduleRecompute();
      return;
    }
    if (u.topic == MqttTopics.widgets(_ns)) {
      _lastWidgetsJson = u.payloadAsString;
      _widgetsCtrl.add(_lastWidgetsJson!);
      _scheduleRecompute();
      return;
    }
    if (u.topic.startsWith('${MqttTopics.root(_ns)}/device/') && u.topic.endsWith('/state')) {
      final deviceId = u.topic.split('/')[-2]; // last segment before state
      DeviceStateApplier(_store).apply(deviceId, u.payloadAsString);
      return;
    }
    // here later: device/{id}/state → DeviceStateApplier
  }

  void _scheduleRecompute() {
    if (_lastControllersJson == null || _lastWidgetsJson == null) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 80), () async {
      try {
        // Parse in isolate (compute)
        final result = await compute(_parseInIsolate, [_lastControllersJson!, _lastWidgetsJson!]);
        final devices = result.devices;
        await _persist.upsertAll(devices);
        await _persist.deleteAllExcept(devices.map((d) => d.id).toSet());
        debugPrint('[MQTT][repo] persisted ${devices.length} devices');
      } catch (e, st) {
        debugPrint('[MQTT][repo] recompute error: $e\n$st');
      }
    });
  }

  static SnapshotDevicesResult _parseInIsolate(List<String> args) {
    return mapControllersAndWidgets(args[0], args[1]);
  }

  void dispose() {
    _debounce?.cancel();
    _sub?.cancel();
    _controllersCtrl.close();
    _widgetsCtrl.close();
  }
}