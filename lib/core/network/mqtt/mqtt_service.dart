import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
  MqttService(this.host, {this.port = 8883, required this.clientId, this.username, this.password, this.secure = true});

  final String host;
  final int port;
  final String clientId;
  final String? username;
  final String? password;
  final bool secure;

  late final MqttServerClient _client = MqttServerClient(host, clientId)
    ..port = port
    ..secure = secure
    ..logging(on: false)
    ..keepAlivePeriod = 45
    ..autoReconnect = true
    ..onDisconnected = _onDisconnected
    ..onConnected = _onConnected
    ..resubscribeOnAutoReconnect = true
    ..onBadCertificate = (dynamic cert) {
      debugPrint('[MQTT] onBadCertificate: ${cert.subject}');
      return true;
    };

  final _updates = StreamController<MqttUpdate>.broadcast();
  Stream<MqttUpdate> get updates => _updates.stream;

  bool _connecting = false;

  bool get isConnected => _client.connectionStatus?.state == MqttConnectionState.connected;

  Future<void> connect() async {
    if (_connecting || isConnected) return;
    _connecting = true;
    try {
      final connMess = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean()
          .withWillTopic('elx/clients/$clientId/status')
          .withWillMessage('offline')
          .withWillQos(MqttQos.atLeastOnce);
      _client.connectionMessage = connMess;

      debugPrint('[MQTT] connecting to $host:$port as $clientId …');
      try {
        // Если брокер требует V3.1.1 — оставить
        _client.setProtocolV311();
        await _client.connect(username, password);
      } catch (e) {
        debugPrint('[MQTT] connect error: $e');
        return; // не rethrow — сервис остаётся жив, просто не подключен
      }

      final st = _client.connectionStatus?.state;
      debugPrint('[MQTT] connect status: $st');
      if (!isConnected) return;

      _client.updates?.listen((events) {
        for (final evt in events) {
          final rec = evt.payload as MqttPublishMessage;
          final bytes = rec.payload.message;
          final data = List<int>.from(bytes);
          _updates.add(MqttUpdate(evt.topic, data));
          debugPrint('[MQTT] <= ${evt.topic}: ${utf8.decode(data, allowMalformed: true)}');
        }
      });

      publish('elx/clients/$clientId/status', 'online',
          retain: true, qos: MqttQos.atLeastOnce);
    } finally {
      _connecting = false;
    }
  }

  void _onConnected() {
    debugPrint('[MQTT] Connected to $host:$port as $clientId');
  }
  void _onDisconnected() {
    debugPrint('[MQTT] Disconnected!');
  }

  Future<void> subscribe(String topic, {MqttQos qos = MqttQos.atLeastOnce}) async {
    if (!isConnected) {
      debugPrint('[MQTT] skip subscribe("$topic"): not connected');
      return;
    }
    _client.subscribe(topic, qos);
  }

  Future<void> publish(String topic, String data,
      {bool retain = false, MqttQos qos = MqttQos.atLeastOnce}) async {
    if (!isConnected) {
      debugPrint('[MQTT] skip publish("$topic"): not connected');
      return;
    }
    final builder = MqttClientPayloadBuilder()..addUTF8String(data);
    _client.publishMessage(topic, qos, builder.payload!, retain: retain);
  }

  Future<void> disconnect() async {
    publish('elx/clients/$clientId/status', 'offline', retain: true);
    _client.disconnect();
  }
}