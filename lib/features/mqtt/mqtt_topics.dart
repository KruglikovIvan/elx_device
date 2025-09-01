class MqttTopics {
  static String root(String ns) => '$ns/v1';

  static String cfgControllers(String ns) => '${root(ns)}/client/configs/controllers';
  static String widgets(String ns) => '${root(ns)}/client/widgets';

  static String clientStatus(String ns, String clientId) => '${root(ns)}/clients/$clientId/status';

  static String deviceState(String ns, String id) => '${root(ns)}/device/$id/state';
  static String deviceCmd(String ns, String id) => '${root(ns)}/device/$id/cmd';
}