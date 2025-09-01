import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../objectbox.g.dart';
import '../../data/local/objectbox_store.dart';
import '../../data/models/device_obx.dart';
import '../../data/models/room_obx.dart';

final objectBoxProvider = FutureProvider<AppObjectBox>((ref) async {
  final obx = await AppObjectBox.create();
  ref.onDispose(() => obx.close());
  return obx;
});

final roomsBoxProvider   = Provider<Box<RoomObx>>((ref) => ref.watch(objectBoxProvider).requireValue.rooms);
final devicesBoxProvider = Provider<Box<DeviceObx>>((ref) => ref.watch(objectBoxProvider).requireValue.devices);

final seedProvider = FutureProvider<void>((ref) async {
  final obx = await ref.watch(objectBoxProvider.future);
  if (obx.rooms.isEmpty()) {
    final bedroom  = RoomObx(title: 'Спальня', subtitle: '3 устройства', image: 'assets/images/rooms/bedroom.jpg',
      temperatureC: 24, humidityPct: 30);
    final bathroom = RoomObx(title: 'Ванная', subtitle: '3 устройстваа', image: 'assets/images/rooms/bathroom.jpg',
      temperatureC: 25, humidityPct: 40);
    final kitchen  = RoomObx(title: 'Кухня', subtitle: '3 устройства', image: 'assets/images/rooms/kitchen.jpg',
      temperatureC: 23, humidityPct: 35);

    obx.rooms.putMany([bedroom, bathroom, kitchen]);

    final d1 = DeviceObx(type: DeviceType.light, typeName: 'Освещение', name: 'Philips hue', icon: 'assets/icons/lamp_icon.svg', enabled: true)..room.target = bedroom;
    final d2 = DeviceObx(type: DeviceType.airConditioner, typeName: 'Кондиционер', name: 'LG I12CGH', icon: 'assets/icons/air_conditioner_icon.svg', consumption: 11)..room.target = bedroom;
    final d3 = DeviceObx(type: DeviceType.airPurifier, typeName: 'Очиститель воздуха', name: 'Xiaomi', icon: 'assets/icons/air_purifier_icon.svg', enabled: true)..room.target = kitchen;
    obx.devices.putMany([d1, d2, d3]);
  }
});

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
  final box = ref.watch(roomsBoxProvider);
  return RoomsRepoImpl(box);
});

abstract class DevicesRepo {
  Stream<List<DeviceObx>> watchAll();
  Stream<DeviceObx?> watchById(int deviceId);
  Stream<List<DeviceObx>> watchByRoomId(int roomId);
  Future<void> toggle(int deviceId, bool value);
  Future<void> updatePartial(int deviceId, void Function(DeviceObx d) apply);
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
  Future<void> toggle(int deviceId, bool value) async {
    final d = _devices.get(deviceId);
    if (d == null) return;
    d.enabled = value;
    _devices.put(d);
  }

  @override
  Future<void> updatePartial(int deviceId, void Function(DeviceObx d) apply) async {
    final d = _devices.get(deviceId);
    if (d == null) return;
    apply(d);
    _devices.put(d);
  }
}

final devicesRepoProvider = Provider<DevicesRepo>((ref) {
  final box = ref.watch(devicesBoxProvider);
  return DevicesRepoImpl(box);
});