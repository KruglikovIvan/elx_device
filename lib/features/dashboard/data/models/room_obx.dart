import 'package:objectbox/objectbox.dart';

import 'device_obx.dart';

@Entity()
class RoomObx {
  RoomObx({
    this.id = 0,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  @Id()
  int id;

  String title;
  String subtitle;
  String image;

  @Backlink('room')
  final devices = ToMany<DeviceObx>();
}