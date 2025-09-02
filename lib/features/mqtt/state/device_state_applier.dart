import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:elx_device/objectbox.g.dart';
import 'package:elx_device/features/dashboard/data/models/device_obx.dart';
import 'package:elx_device/features/dashboard/data/models/device_shadow_obx.dart';

int? _isoToMillis(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  try { return DateTime.parse(iso).toUtc().millisecondsSinceEpoch; } catch (_) { return null; }
}

class DeviceStateApplier {
  DeviceStateApplier(this.store);
  final Store store;

  /// payload — JSON state text, expect fields: ts, seq, on, brightness, hsv{h,s,v}, tempSetpoint, mode, consumption
  void apply(String deviceId, String payload) {
    final map = json.decode(payload) as Map<String, dynamic>;
    final ts  = _isoToMillis(map['ts'] as String?);
    final seq = (map['seq'] is int) ? map['seq'] as int : null;
    final etag = sha1.convert(utf8.encode(payload)).toString();
    final now  = DateTime.now().millisecondsSinceEpoch;

    final box = store.box<DeviceObx>();
    final q = box.query(DeviceObx_.deviceId.equals(deviceId)).build();
    final dev = q.findFirst();
    q.close();
    if (dev == null) return;

    // Protection from old updates
    if (seq != null && dev.stateSeq != null && seq <= dev.stateSeq!) return;
    if (seq == null && dev.stateEtag != null && dev.stateEtag == etag) return;
    if (ts  != null && dev.stateTsMillis != null && ts <= dev.stateTsMillis!) return;

    // Patch only state fields
    if (map.containsKey('on'))         dev.enabled = (map['on'] as bool?) ?? dev.enabled;
    if (map.containsKey('brightness')) dev.brightness = (map['brightness'] as num?)?.toInt() ?? dev.brightness;

    if (map['hsv'] is Map) {
      final hsv = (map['hsv'] as Map).cast<String, dynamic>();
      dev.hue = (hsv['h'] as num?)?.toDouble() ?? dev.hue;
      dev.sat = (hsv['s'] as num?)?.toDouble() ?? dev.sat;
      dev.val = (hsv['v'] as num?)?.toDouble() ?? dev.val;
    }
    if (map.containsKey('tempSetpoint')) dev.tempSetpoint = (map['tempSetpoint'] as num?)?.toInt() ?? dev.tempSetpoint;
    if (map.containsKey('mode'))         dev.mode = (map['mode'] as num?)?.toInt() ?? dev.mode;
    if (map.containsKey('consumption'))  dev.consumption = (map['consumption'] as num?)?.toInt() ?? dev.consumption;

    dev.online = true;
    dev.stateTsMillis = ts ?? dev.stateTsMillis;
    dev.lastSeenMillis = now;
    dev.stateSeq = seq ?? dev.stateSeq;
    dev.stateEtag = etag;

    box.put(dev, mode: PutMode.put);

    // Save a "shadow" of the state (for debugging/reinterpretation)
    final sbox = store.box<DeviceShadowObx>();
    sbox.put(DeviceShadowObx(
      deviceId: deviceId,
      rawStateJson: payload,
      tsMillis: ts ?? now,
      seq: seq,
      etag: etag,
    ));
  }
}