import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room.dart';
import '../models/room_card_item.dart';

final currentRoomIdProvider = Provider<String>((ref) {
  throw UnimplementedError('currentRoomIdProvider must be overridden in route scope');
});

final roomProvider = FutureProvider.family<Room, String>((ref, id) async {
  final room = DemoRooms.map[id];
  if (room == null) throw StateError('Room $id not found');
  return room;
});