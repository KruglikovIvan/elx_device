class MqttTopics {
  static String root(String ns) => '$ns/v1';

  static String controllers(String ns) => '${root(ns)}/client/configs/controllers';
  static String widgets(String ns)     => '${root(ns)}/client/widgets';

// TODO: When command/state topics appear, add them here.
}