import 'package:objectbox/objectbox.dart';

@Entity()
class DeviceShadowObx {
  DeviceShadowObx({
    required this.deviceId,
    required this.rawStateJson,
    required this.tsMillis,
    this.seq,
    this.etag,
  });

  @Id()
  int dbid = 0;

  @Index()
  String deviceId;

  String rawStateJson;

  @Index()
  int tsMillis;

  int? seq;
  String? etag;
}