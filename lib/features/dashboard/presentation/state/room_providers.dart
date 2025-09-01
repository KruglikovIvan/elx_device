import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/room_obx.dart';
import 'obx_providers.dart';

final currentRoomIdProvider = Provider<int>((_) {
  throw UnimplementedError('currentRoomIdProvider must be overridden in route scope');
});

final roomByIdProvider = StreamProvider.family<RoomObx?, int>((ref, roomId) {
  final repo = ref.watch(roomsRepoProvider);
  return repo.watchById(roomId);
});

final roomsAllProvider = StreamProvider<List<RoomObx>>((ref) {
  final repo = ref.watch(roomsRepoProvider);
  return repo.watchAll();
});