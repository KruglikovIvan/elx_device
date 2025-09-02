import 'package:objectbox/objectbox.dart';
import 'package:elx_device/features/dashboard/data/models/room_obx.dart';

/// Bitmask of capabilities - a cheap check in runtime
class DeviceCaps {
  static const onOff       = 1 << 0; // switch relay
  static const brightness  = 1 << 1; // 0..100
  static const hsv         = 1 << 2; // hue/sat/val
  static const tempSet     = 1 << 3; // setpoint
  static const mode        = 1 << 4; // modes
  static const powerMeter  = 1 << 5; // consumption
  static const sensorBool  = 1 << 6; // discrete sensor (motion etc.)
  static const sensorTemp  = 1 << 7; // temperature sensor
  // expandable without logic migrations
}

enum DeviceType {
  relay,
  discrete,
  ds18b20,
  dht,
  fanCoil,
  dimmer,
  rgb,
  airPurifier,
  airConditioner,
  fan,
  smartTv,
}

@Entity()
class DeviceObx {
  DeviceObx({
    required this.id,          // deterministic hash(deviceId)
    required this.deviceId,    // string ID from broker (relay_998193)
    this.widgetId,             // widget id (if any)
    required this.typeIndex,   // enum → byte
    required this.capabilities,

    required this.name,        // display name (from widgets; fallback: controllers/deviceId)
    required this.icon,        // icon key for UI
    required this.typeLabel,   // human-readable type (“Relay”, “Sensor”)

    // connection to the room - if the server gives
    this.roomId,

    // state
    this.enabled = false,
    this.brightness,
    this.hue,
    this.sat,
    this.val,
    this.tempSetpoint,
    this.mode,
    this.consumption,

    this.online = false,

    // ts/seq/etag utility for fault tolerance
    this.configTsMillis,
    this.stateTsMillis,
    this.lastSeenMillis,
    this.stateSeq,     // monotonic counter/seq from payload (if any)
    this.stateEtag,    // hash of the last state to discard duplicates
  });

  @Id()
  int id; // = hash(deviceId) for put to be idempotent

  @Index()
  String deviceId;

  String? widgetId;

  @Property(type: PropertyType.byte)
  @Index()
  int typeIndex; // DeviceType.values[typeIndex]
  DeviceType get type => DeviceType.values[typeIndex];

  @Property(type: PropertyType.short)
  @Index()
  int capabilities;

  @Index()
  String name;
  String icon;
  String typeLabel;

  // connection to the room from the server model (if it appears)
  String? roomId;
  final room = ToOne<RoomObx>(); // local connection (does not interfere with roomId)

  // ---- Current status
  bool enabled;

  int? brightness;   // 0..100
  double? hue;       // 0..360
  double? sat;       // 0..1
  double? val;       // 0..1
  int? tempSetpoint; // °C (int)
  int? mode;         // modes, code/index
  int? consumption;  // W/Wh

  bool online;

  // ---- Timestamps/idempotency
  @Index()
  int? configTsMillis; // ts from controllers/widgets (ISO → millis)

  @Index()
  int? stateTsMillis;  // ts from device/*/state (ISO → millis)
  @Index()
  int? lastSeenMillis; // when was the last message received (now)

  // For QoS1 duplicates/reorders:
  int? stateSeq;   // monotonous seq if sent
  String? stateEtag; // sha1(payload), if seq is not present
}