import 'package:objectbox/objectbox.dart';

@Entity()
class RoomObx {
  RoomObx({
    this.id = 0,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  @Id()
  int id;

  @Unique()
  String slug;

  String title;
  String subtitle;
  String image;

  @Backlink('room')
  final devices = ToMany<DeviceObx>();
}

@Entity()
class DeviceObx {
  DeviceObx({this.id = 0, required this.type, required this.name, required this.icon, this.enabled = false});

  @Id()
  int id;
  String type;
  String name;
  String icon;
  bool enabled;

  final room = ToOne<RoomObx>();
}