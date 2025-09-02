import 'dart:convert';
import 'package:elx_device/features/common/stable_id.dart';
import 'package:elx_device/features/dashboard/data/models/device_obx.dart';

class SnapshotDevicesResult {
  final List<DeviceObx> devices;
  final int? configTsMillis;
  SnapshotDevicesResult(this.devices, this.configTsMillis);
}

int? _isoToMillis(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  try { return DateTime.parse(iso).toUtc().millisecondsSinceEpoch; } catch (_) { return null; }
}

/// controllersJson и widgetsJson — texts from the broker.
SnapshotDevicesResult mapControllersAndWidgets(String controllersJson, String widgetsJson) {
  final c = json.decode(controllersJson) as Map<String, dynamic>;
  final w = json.decode(widgetsJson)     as Map<String, dynamic>;

  final tsC = _isoToMillis(c['TimeStamp'] as String?);
  final tsW = _isoToMillis(w['TimeStamp'] as String?);
  final configTs = [tsC, tsW].whereType<int>().fold<int?>(null, (a, b) => a == null ? b : (a > b ? a : b));

  final list = (c['SmartBoxControllerList'] as List).cast<Map<String, dynamic>>();
  final ctrl = list.isNotEmpty ? list.first : <String, dynamic>{};

  final relayDevices    = (ctrl['RelayDeviceList']    as List? ?? const []).cast<Map<String, dynamic>>();
  final discreteDevices = (ctrl['DiscreteDeviceList'] as List? ?? const []).cast<Map<String, dynamic>>();

  final relayWidgets    = (w['RelayWidgetList']    as List? ?? const []).cast<Map<String, dynamic>>();
  final discreteWidgets = (w['DiscreteWidgetList'] as List? ?? const []).cast<Map<String, dynamic>>();

  // Quick indexes by IdDevice -> widget
  final relayWByDev = { for (final jw in relayWidgets)    (jw['IdDevice'] as String) : jw };
  final discWByDev  = { for (final jw in discreteWidgets) (jw['IdDevice'] as String) : jw };

  final devices = <DeviceObx>[];

  // RELAY
  for (final jd in relayDevices) {
    final idStr = jd['Id'] as String;
    final nameCtrl = (jd['Name'] as String?)?.trim();
    final w = relayWByDev[idStr];
    final widgetName = (w?['Name'] as String?)?.trim();
    final typeLabel = 'Реле';
    final name = (widgetName?.isNotEmpty == true ? widgetName : (nameCtrl?.isNotEmpty == true ? nameCtrl : idStr))!;
    final icon = _pickIcon(name, DeviceType.relay);

    devices.add(DeviceObx(
      id: stableIdFromString(idStr),
      deviceId: idStr,
      widgetId: w?['Id'] as String?,
      typeIndex: DeviceType.relay.index,
      capabilities: DeviceCaps.onOff,
      name: name,
      icon: icon,
      typeLabel: typeLabel,
      roomId: w?['IdRoom'] as String?,
      configTsMillis: configTs,
      lastSeenMillis: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  // DISCRETE (motion sensor/input)
  for (final jd in discreteDevices) {
    final idStr = jd['Id'] as String;
    final nameCtrl = (jd['Name'] as String?)?.trim();
    final w = discWByDev[idStr];
    final widgetName = (w?['Name'] as String?)?.trim();
    final typeLabel = 'Дискретный вход';
    final name = (widgetName?.isNotEmpty == true ? widgetName : (nameCtrl?.isNotEmpty == true ? nameCtrl : idStr))!;
    final icon = _pickIcon(name, DeviceType.discrete);

    devices.add(DeviceObx(
      id: stableIdFromString(idStr),
      deviceId: idStr,
      widgetId: w?['Id'] as String?,
      typeIndex: DeviceType.discrete.index,
      capabilities: DeviceCaps.sensorBool,
      name: name,
      icon: icon,
      typeLabel: typeLabel,
      roomId: w?['IdRoom'] as String?,
      configTsMillis: configTs,
      lastSeenMillis: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  // TODO: when the server starts giving out DS18B20/DHT/Dimmer/... — add the same blocks here.

  // Stable sorting
  devices.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return SnapshotDevicesResult(devices, configTs);
}

String _pickIcon(String title, DeviceType type) {
  final t = title.toLowerCase();
  if (t.contains('кондиц') || (t.contains('air') && t.contains('cond'))) return 'ac';
  if (t.contains('ламп')  || t.contains('свет'))                         return 'bulb';
  if (t.contains('очист') || t.contains('purif'))                        return 'air_purifier';
  if (t.contains('тв')    || t.contains('tv'))                           return 'tv';
  if (t.contains('вентил')|| t.contains('fan'))                          return 'fan';
  switch (type) {
    case DeviceType.relay:       return 'bulb';
    case DeviceType.discrete:    return 'sensor';
    case DeviceType.dimmer:      return 'bulb';
    case DeviceType.rgb:         return 'bulb';
    case DeviceType.airPurifier: return 'air_purifier';
    case DeviceType.airConditioner: return 'ac';
    case DeviceType.fan:         return 'fan';
    case DeviceType.smartTv:     return 'tv';
    default: return 'device';
  }
}