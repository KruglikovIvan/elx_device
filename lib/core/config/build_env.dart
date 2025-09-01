class BuildEnv {
  static const mqttHost = String.fromEnvironment('MQTT_HOST', defaultValue: 'reg.mymqtt.ru');
  static const mqttPort = int.fromEnvironment('MQTT_PORT', defaultValue: 8883);
  static const mqttSecure = bool.fromEnvironment('MQTT_SECURE', defaultValue: true);

  static const mqttNamespace = String.fromEnvironment('MQTT_NAMESPACE', defaultValue: 'ELX000320');
}