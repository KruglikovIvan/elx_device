import 'dart:async';
import 'dart:convert';
import 'package:elx_device/features/mqtt/mqtt_topics.dart';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttUpdate {
  final String topic;
  final List<int> payloadRaw;
  String get payloadAsString => utf8.decode(payloadRaw);
  MqttUpdate(this.topic, this.payloadRaw);
}

class MqttService {
  MqttService(
      this.host, {
        this.port = 8883,
        required this.clientId,
        required this.namespace,
        this.username,
        this.password,
        this.secure = true,
        int keepAliveSeconds = 45,
      }) : _keepAlive = keepAliveSeconds;

  final String host;
  final int port;
  final String clientId;
  final String namespace;
  final String? username;
  final String? password;
  final bool secure;
  final int _keepAlive;

  late final MqttServerClient _client = MqttServerClient(host, clientId)
    ..port = port
    ..secure = secure
    ..logging(on: false)
    ..keepAlivePeriod = _keepAlive
    ..autoReconnect = true
    ..resubscribeOnAutoReconnect = true
    ..onDisconnected = _onDisconnected
    ..onConnected = _onConnected
    ..connectTimeoutPeriod = 12000;

  final _updates = StreamController<MqttUpdate>.broadcast();
  Stream<MqttUpdate> get updates => _updates.stream;

  final _connState = StreamController<MqttConnectionState>.broadcast();
  Stream<MqttConnectionState> get connectionStates => _connState.stream;

  bool _connecting = false;
  bool get isConnected => _client.connectionStatus?.state == MqttConnectionState.connected;

  Future<void> connect() async {
    if (_connecting || isConnected) return;
    _connecting = true;
    try {
      final willTopic = MqttTopics.clientStatus(namespace, clientId);
      final connMess = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean()
          .withWillTopic(willTopic)
          .withWillMessage('offline')
          .withWillQos(MqttQos.atLeastOnce)
          .withWillRetain();
      _client.connectionMessage = connMess;

      debugPrint('[MQTT][svc] connecting to $host:$port as $clientId …');
      try {
        _client.setProtocolV311();
        await _client.connect(username, password);
      } catch (e) {
        debugPrint('[MQTT][svc] connect error: $e');
        return;
      }

      final st = _client.connectionStatus?.state;
      _connState.add(_client.connectionStatus?.state ?? MqttConnectionState.faulted);
      debugPrint('[MQTT][svc] connect status: $st');
      if (!isConnected) return;

      _client.updates?.listen((events) {
        for (final evt in events) {
          final rec = evt.payload as MqttPublishMessage;
          final data = List<int>.from(rec.payload.message);
          _updates.add(MqttUpdate(evt.topic, data));
        }
      });

      await publish(willTopic, 'online', retain: true, qos: MqttQos.atLeastOnce);
    } finally {
      _connecting = false;
    }
  }

  Future<void> connectWithRetry({int maxAttempts = 6}) async {
    var attempt = 0;
    while (!isConnected && attempt < maxAttempts) {
      await connect();
      if (isConnected) break;
      final base = 1000 * (1 << attempt); // 1s,2s,4s,8s...
      final backoff = base.clamp(1000, 15000);
      await Future.delayed(Duration(milliseconds: backoff + (backoff * 0.1).toInt())); // +10% jitter
      attempt++;
    }
  }

  void _onConnected() {
    _connState.add(MqttConnectionState.connected);
    debugPrint('[MQTT][svc] Connected');
  }
  void _onDisconnected() {
    _connState.add(MqttConnectionState.disconnected);
    debugPrint('[MQTT][svc] Disconnected');
  }

  Future<void> subscribe(String topic, {MqttQos qos = MqttQos.atLeastOnce}) async {
    if (!isConnected) {
      debugPrint('[MQTT][svc] skip subscribe("$topic"): not connected');
      return;
    }
    _client.subscribe(topic, qos);
  }

  Future<void> publish(String topic, String data,
      {bool retain = false, MqttQos qos = MqttQos.atLeastOnce}) async {
    if (!isConnected) {
      debugPrint('[MQTT][svc] skip publish("$topic"): not connected');
      return;
    }
    final builder = MqttClientPayloadBuilder()..addUTF8String(data);
    _client.publishMessage(topic, qos, builder.payload!, retain: retain);
  }

  Future<void> disconnect() async {
    try {
      await publish(MqttTopics.clientStatus(namespace, clientId), 'offline', retain: true);
    } catch (_) {/* ignore */}
    _client.disconnect();
    await _updates.close();
    await _connState.close();
  }
}