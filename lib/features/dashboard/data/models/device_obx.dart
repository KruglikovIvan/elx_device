import 'package:elx_device/features/dashboard/data/models/room_obx.dart';
import 'package:objectbox/objectbox.dart';

@Entity()
class DeviceObx {
  DeviceObx({
    this.id = 0,
    required this.type,
    required this.name,
    required this.icon,
    this.enabled = false,
    this.tempSetpoint,
    this.mode,
    this.brightness,
    this.hue, this.sat, this.val,
    this.consumption,
  });

  @Id()
  int id;

  String type;
  String name;
  String icon;
  bool enabled;

  final room = ToOne<RoomObx>();

  int? tempSetpoint;
  int? mode;

  int? brightness;
  double? hue;
  double? sat;
  double? val;

  int? consumption;
}