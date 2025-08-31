import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/room_obx.dart';
import '../models/room.dart';
import '../models/room_card_item.dart';
import 'obx_providers.dart';

final currentRoomSlugProvider = Provider<String?>((_) {
  throw UnimplementedError('currentRoomIdProvider must be overridden in route scope');
});

final roomBySlugProvider = StreamProvider.family<RoomObx?, String>((ref, slug) {
  final repo = ref.watch(roomsRepoProvider) as RoomsRepoImpl;
  return repo.watchBySlug(slug);
});