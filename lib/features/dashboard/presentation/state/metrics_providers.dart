import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'room_providers.dart';

class RoomMetrics {
  const RoomMetrics({this.tempC, this.humidity});
  final int? tempC;
  final int? humidity;
}

final roomMetricsProvider = StreamProvider.family<RoomMetrics, int>((ref, roomId) {
  final roomStream = ref.watch(roomByIdProvider(roomId).stream);
  return roomStream.map((room) => RoomMetrics(
    tempC: room?.temperatureC,
    humidity: room?.humidityPct,
  ));
});

final homeMetricsProvider = StreamProvider<RoomMetrics>((ref) async* {
  final roomsStream = ref.watch(roomsAllProvider.stream);
  await for (final rooms in roomsStream) {
    if (rooms.isEmpty) {
      yield const RoomMetrics();
    } else {
      final first = rooms.first;
      yield RoomMetrics(tempC: first.temperatureC, humidity: first.humidityPct);
    }
  }
});