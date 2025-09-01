import 'package:objectbox/objectbox.dart';
import 'device_obx.dart';

@Entity()
class RoomObx {
  RoomObx({
    this.id = 0,
    required this.title,
    required this.subtitle,
    required this.image,
    this.temperatureC,
    this.humidityPct,
  });

  @Id()
  int id;

  String title;
  String subtitle;
  String image;

  int? temperatureC;
  int? humidityPct;

  @Backlink('room')
  final devices = ToMany<DeviceObx>();
}