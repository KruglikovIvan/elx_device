import 'package:objectbox/objectbox.dart';

enum CmdStatus { pending, sent, ackOk, ackErr, timeout, canceled }

@Entity()
class PendingCommandObx {
  PendingCommandObx({
    required this.cmdId,
    required this.deviceId,
    required this.topic,         // where was it published
    required this.payloadJson,   // what was published
    required this.qos,           // 0/1
    required this.createdAt,
    this.sentAt,
    this.completedAt,
    this.statusIndex = 0,
    this.error,
    this.attempts = 0,
    this.backoffMs = 1000,
  });

  @Id()
  int id = 0;

  @Index()
  String cmdId;

  @Index()
  String deviceId;

  String topic;
  String payloadJson;

  @Property(type: PropertyType.byte)
  int qos;

  @Property(type: PropertyType.byte)
  int statusIndex; // CmdStatus

  String? error;

  @Index()
  int createdAt;
  int? sentAt;
  int? completedAt;

  @Index()
  int attempts;

  int backoffMs;
}