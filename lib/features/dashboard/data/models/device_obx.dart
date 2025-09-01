import 'package:elx_device/features/dashboard/data/models/room_obx.dart';
import 'package:objectbox/objectbox.dart';

enum DeviceType { light, airPurifier, fan, smartTv, airConditioner, smartLight }

@Entity()
class DeviceObx {
  DeviceObx({
    this.id = 0,
    DeviceType? type,
    required this.typeName,
    required this.name,
    required this.icon,
    this.enabled = false,
    this.tempSetpoint,
    this.mode,
    this.brightness,
    this.hue,
    this.sat,
    this.val,
    this.consumption,
  }) : typeIndex = (type ?? DeviceType.light).index;

  @Id()
  int id;

  @Property(type: PropertyType.byte)
  @Index()
  int typeIndex;

  DeviceType get type => DeviceType.values[typeIndex];
  set type(DeviceType v) => typeIndex = v.index;

  String typeName;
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