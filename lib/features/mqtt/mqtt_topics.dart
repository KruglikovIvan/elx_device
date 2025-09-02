class MqttTopics {
  static String root(String ns) => '$ns/v1';

  static String cfgControllers(String ns) => '${root(ns)}/client/configs/controllers';
  static String widgets(String ns) => '${root(ns)}/client/widgets';

  static String cfgReq(String ns) => '${root(ns)}/client/configs/req';
  static String cfgRsp(String ns) => '${root(ns)}/client/configs/rsp';

  static String clientStatus(String ns, String clientId) => '${root(ns)}/clients/$clientId/status';

  static String deviceState(String ns, String id) => '${root(ns)}/device/$id/state';
  static String deviceCmd(String ns, String id) => '${root(ns)}/device/$id/cmd';

  static String deviceStateAll(String ns) => '${root(ns)}/device/+/state';
}