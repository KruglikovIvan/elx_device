import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/device_obx.dart';
import 'obx_providers.dart';

final devicesAllProvider = StreamProvider.autoDispose<List<DeviceObx>>((ref) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchAll();
});

final devicesByRoomIdProvider = StreamProvider.family.autoDispose<List<DeviceObx>, int>((ref, roomId) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchByRoomId(roomId);
});

final currentDeviceIdProvider = Provider<int?>((_) => null);

final deviceByIdProvider = StreamProvider.family<DeviceObx?, int>((ref, deviceId) {
  final repo = ref.watch(devicesRepoProvider);
  return repo.watchById(deviceId);
});