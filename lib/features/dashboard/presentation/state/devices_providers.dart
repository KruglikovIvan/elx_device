import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../objectbox.g.dart';
import 'obx_providers.dart';
import '../../data/models/room_obx.dart';

final devicesAllProvider = StreamProvider.autoDispose((ref) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchAll();
});

final devicesByRoomSlugProvider = StreamProvider.family.autoDispose<List<DeviceObx>, String>((ref, slug) async* {
  final rooms = ref.watch(roomsBoxProvider);
  final room = rooms.query(RoomObx_.slug.equals(slug)).build().findFirst();
  if (room == null) {
    yield <DeviceObx>[];
    return;
  }
  final repo = ref.watch(devicesRepoProvider);
  yield* repo.watchByRoomId(room.id);
});