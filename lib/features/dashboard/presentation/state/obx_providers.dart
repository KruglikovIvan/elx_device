import 'package:elx_device/features/mqtt/device_commander.dart';
import 'package:elx_device/features/mqtt/mqtt_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../objectbox.g.dart';
import '../../data/local/objectbox_store.dart';
import '../../data/models/device_obx.dart';
import '../../data/models/device_shadow_obx.dart';
import '../../data/models/pending_command_obx.dart';
import '../../data/models/room_obx.dart';

final appObjectBoxProvider = Provider<AppObjectBox>((_) => throw UnimplementedError());
final storeProvider = Provider<Store>((ref) => ref.watch(appObjectBoxProvider).store);

final roomsBoxProvider = Provider<Box<RoomObx>>((ref) => ref.watch(appObjectBoxProvider).rooms);
final devicesBoxProvider= Provider<Box<DeviceObx>>((ref) => ref.watch(appObjectBoxProvider).devices);
final deviceShadowsBoxProvider = Provider<Box<DeviceShadowObx>>((ref) => Box<DeviceShadowObx>(ref.watch(storeProvider)));
final pendingCmdBoxProvider    = Provider<Box<PendingCommandObx>>((ref)=> Box<PendingCommandObx>(ref.watch(storeProvider)));

// final seedProvider = FutureProvider<void>((ref) async {
//   final obx = await ref.watch(objectBoxProvider.future);
//   if (obx.rooms.isEmpty()) {
//     final bedroom  = RoomObx(title: 'Спальня', subtitle: '3 устройства', image: 'assets/images/rooms/bedroom.jpg',
//       temperatureC: 24, humidityPct: 30);
//     final bathroom = RoomObx(title: 'Ванная', subtitle: '3 устройстваа', image: 'assets/images/rooms/bathroom.jpg',
//       temperatureC: 25, humidityPct: 40);
//     final kitchen  = RoomObx(title: 'Кухня', subtitle: '3 устройства', image: 'assets/images/rooms/kitchen.jpg',
//       temperatureC: 23, humidityPct: 35);
//
//     obx.rooms.putMany([bedroom, bathroom, kitchen]);
//
//     final d1 = DeviceObx(type: DeviceType.light, typeName: 'Освещение', name: 'Philips hue', icon: 'assets/icons/lamp_icon.svg', enabled: true)..room.target = bedroom;
//     final d2 = DeviceObx(type: DeviceType.airConditioner, typeName: 'Кондиционер', name: 'LG I12CGH', icon: 'assets/icons/air_conditioner_icon.svg', consumption: 11)..room.target = bedroom;
//     final d3 = DeviceObx(type: DeviceType.airPurifier, typeName: 'Очиститель воздуха', name: 'Xiaomi', icon: 'assets/icons/air_purifier_icon.svg', enabled: true)..room.target = kitchen;
//     obx.devices.putMany([d1, d2, d3]);
//   }
// });

abstract class RoomsRepo {
  Future<RoomObx?> get(int id);
  Stream<RoomObx?> watchById(int roomId);
  Stream<List<RoomObx>> watchAll();
}

class RoomsRepoImpl implements RoomsRepo {
  RoomsRepoImpl(this._rooms);
  final Box<RoomObx> _rooms;

  @override
  Future<RoomObx?> get(int id) async => _rooms.get(id);

  @override
  Stream<RoomObx?> watchById(int roomId) =>
      _rooms.query(RoomObx_.id.equals(roomId))
          .watch(triggerImmediately: true)
          .map((q) => q.findFirst());

  @override
  Stream<List<RoomObx>> watchAll() =>
      _rooms.query().watch(triggerImmediately: true).map((q) => q.find());
}

final roomsRepoProvider = Provider<RoomsRepo>((ref) {
  return RoomsRepoImpl(ref.watch(roomsBoxProvider));
});

abstract class DevicesRepo {
  Stream<List<DeviceObx>> watchAll();
  Stream<DeviceObx?> watchById(int deviceId);
  Stream<List<DeviceObx>> watchByRoomId(int roomId);

  Future<void> toggleViaCommand(int deviceId, bool value);
  Future<void> updateLocalMeta(int deviceId, void Function(DeviceObx d) apply);
}

class DevicesRepoImpl implements DevicesRepo {
  DevicesRepoImpl(this._devices);
  final Box<DeviceObx> _devices;

  @override
  Stream<List<DeviceObx>> watchAll() =>
      _devices.query().watch(triggerImmediately: true).map((q) => q.find());

  @override
  Stream<DeviceObx?> watchById(int deviceId) =>
      _devices.query(DeviceObx_.id.equals(deviceId))
          .watch(triggerImmediately: true)
          .map((q) => q.findFirst());

  @override
  Stream<List<DeviceObx>> watchByRoomId(int roomId) =>
      _devices.query(DeviceObx_.room.equals(roomId))
          .watch(triggerImmediately: true)
          .map((q) => q.find());

  @override
  Future<void> toggleViaCommand(int deviceId, bool value) async {
    // implementation via DeviceCommander
    throw UnimplementedError('wire with deviceCommanderProvider in a feature repo');
  }

  @override
  Future<void> updateLocalMeta(int deviceId, void Function(DeviceObx d) apply) async {
    final d = _devices.get(deviceId);
    if (d == null) return;
    apply(d);
    _devices.put(d); // meta fields (name/icon/room) can be changed locally
  }
}

final devicesRepoProvider = Provider<DevicesRepo>((ref) {
  final box = ref.watch(devicesBoxProvider);
  final cmd = ref.watch(deviceCommanderProvider);
  return _DevicesRepoWithCommander(box, cmd);
});

abstract class DeviceShadowRepo {
  Stream<List<DeviceShadowObx>> watchByDeviceId(String deviceId, {int limit});
}

class DeviceShadowRepoImpl implements DeviceShadowRepo {
  DeviceShadowRepoImpl(this._box);
  final Box<DeviceShadowObx> _box;

  @override
  Stream<List<DeviceShadowObx>> watchByDeviceId(String deviceId, {int limit = 50}) {
    final qb = _box.query(DeviceShadowObx_.deviceId.equals(deviceId));
    qb.order(DeviceShadowObx_.tsMillis, flags: Order.descending);

    return qb
        .watch(triggerImmediately: true)     // <- watch on QueryBuilder
        .map((query) {
      final res = query.find();
      return (res.length > limit) ? res.sublist(0, limit) : res;
    });
  }
}

final deviceShadowRepoProvider = Provider<DeviceShadowRepo>((ref) {
  return DeviceShadowRepoImpl(ref.watch(deviceShadowsBoxProvider));
});

abstract class PendingCmdRepo {
  Stream<List<PendingCommandObx>> watchActive();
  List<PendingCommandObx> pickForRetry({int maxAttempts});
  void put(PendingCommandObx rec);
}

class PendingCmdRepoImpl implements PendingCmdRepo {
  PendingCmdRepoImpl(this._box);
  final Box<PendingCommandObx> _box;

  @override
  Stream<List<PendingCommandObx>> watchActive() {
    final qb = _box
        .query(PendingCommandObx_.statusIndex.notEquals(CmdStatus.ackOk.index))
        .order(PendingCommandObx_.createdAt, flags: Order.descending);

    return qb.watch(triggerImmediately: true).map((query) => query.find());
  }

  @override
  List<PendingCommandObx> pickForRetry({int maxAttempts = 5}) {
    final q = _box.query(
        PendingCommandObx_.statusIndex.oneOf([CmdStatus.pending.index, CmdStatus.timeout.index]) &
        PendingCommandObx_.attempts.lessThan(maxAttempts)
    ).order(PendingCommandObx_.createdAt).build();
    try {
      return q.find();
    } finally {
      q.close();
    }
  }

  @override
  void put(PendingCommandObx rec) => _box.put(rec);
}

class _DevicesRepoWithCommander extends DevicesRepoImpl {
  _DevicesRepoWithCommander(Box<DeviceObx> devices, this._cmd) : super(devices);
  final DeviceCommander _cmd;

  @override
  Future<void> toggleViaCommand(int deviceId, bool value) async {
    final d = _devices.get(deviceId);
    if (d == null) return;
    await _cmd.setRelay(d.deviceId, value); // publishing to /device/{id}/cmd
    // locally enabled don't touch - wait for /state
  }
}

final pendingCmdRepoProvider = Provider<PendingCmdRepo>((ref) {
  return PendingCmdRepoImpl(ref.watch(pendingCmdBoxProvider));
});

final deviceCommanderProvider = Provider<DeviceCommander>((ref) {
  final svc = ref.watch(mqttServiceProvider).maybeWhen(data: (s) => s, orElse: () => null);
  final ns  = ref.read(mqttNamespaceProvider);
  if (svc == null) throw StateError('MQTT not ready');
  return DeviceCommander(svc, ns);
});