import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../objectbox.g.dart';
import '../../data/models/device_obx.dart';
import 'obx_providers.dart';

final devicesAllProvider = StreamProvider.autoDispose((ref) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchAll();
});

final devicesByRoomIdProvider = StreamProvider.family.autoDispose<List<DeviceObx>, int>((ref, roomId) async* {
  final rooms = ref.watch(roomsBoxProvider);
  final room = rooms.query(RoomObx_.id.equals(roomId)).build().findFirst();
  if (room == null) {
    yield <DeviceObx>[];
    return;
  }
  final repo = ref.watch(devicesRepoProvider);
  yield* repo.watchByRoomId(room.id);
});

final currentDeviceIdProvider = Provider<int?>((_) => null);

final deviceByIdProvider = StreamProvider.family<DeviceObx?, int>((ref, deviceId) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchById(deviceId);
});