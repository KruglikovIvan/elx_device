import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../objectbox.g.dart';
import '../../data/local/objectbox_store.dart';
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
    final kitchen = RoomObx(slug: 'bedroom', title: 'Спальня', subtitle: '3 устройства', image: 'assets/images/rooms/bedroom.jpg');
    final bath    = RoomObx(slug: 'bathroom', title: 'Ванная', subtitle: '3 устройстваа', image: 'assets/images/rooms/bathroom.jpg');
    final living  = RoomObx(slug: 'kitchen', title: 'Кухня', subtitle: '3 устройства', image: 'assets/images/rooms/kitchen.jpg');

    obx.rooms.putMany([kitchen, bath, living]);

    final d1 = DeviceObx(name: 'Освещение', icon: 'assets/icons/devices/lamp_icon.svg', enabled: true)..room.target = kitchen;
    final d2 = DeviceObx(name: 'Кондиционер', icon: 'assets/icons/devices/air_conditioner_icon.svg')..room.target = kitchen;
    final d3 = DeviceObx(name: 'Очиститель воздуха', icon: 'assets/icons/devices/air_purifier_icon.svg', enabled: true)..room.target = living;
    obx.devices.putMany([d1, d2, d3]);
  }
});

abstract class RoomsRepo {
  Future<RoomObx?> get(int id);
  Stream<RoomObx?> watch(int id);
  Stream<List<RoomObx>> watchAll();
}

class RoomsRepoImpl implements RoomsRepo {
  RoomsRepoImpl(this._rooms);
  final Box<RoomObx> _rooms;

  @override
  Future<RoomObx?> get(int id) async => _rooms.get(id);

  @override
  Stream<RoomObx?> watch(int id) =>
      _rooms.query(RoomObx_.id.equals(id)).watch(triggerImmediately: true)
          .map((q) => q.findFirst());

  @override
  Stream<List<RoomObx>> watchAll() =>
      _rooms.query().watch(triggerImmediately: true).map((q) => q.find());
}

extension RoomsRepoSlug on RoomsRepoImpl {
  Stream<RoomObx?> watchBySlug(String slug) =>
      _rooms.query(RoomObx_.slug.equals(slug)).watch(triggerImmediately: true)
          .map((q) => q.findFirst());
}

final roomsRepoProvider = Provider<RoomsRepo>((ref) {
  final box = ref.watch(roomsBoxProvider);
  return RoomsRepoImpl(box);
});