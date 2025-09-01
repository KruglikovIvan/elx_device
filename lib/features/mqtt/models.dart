class RelayDevice {
  final String id;
  final String name;
  RelayDevice({required this.id, required this.name});

  factory RelayDevice.fromJson(Map<String, dynamic> j) =>
      RelayDevice(id: j['Id'] as String, name: j['Name'] as String);
}

class DiscreteDevice {
  final String id;
  final String name;
  DiscreteDevice({required this.id, required this.name});

  factory DiscreteDevice.fromJson(Map<String, dynamic> j) =>
      DiscreteDevice(id: j['Id'] as String, name: j['Name'] as String);
}

class ControllersPayload {
  final List<RelayDevice> relays;
  final List<DiscreteDevice> discretes;

  ControllersPayload({required this.relays, required this.discretes});

  factory ControllersPayload.fromJson(Map<String, dynamic> json) {
    final list = (json['SmartBoxControllerList'] as List).cast<Map<String, dynamic>>();
    final c = list.first;

    List<RelayDevice> relays = [];
    if (c['RelayDeviceList'] is List) {
      relays = (c['RelayDeviceList'] as List)
          .cast<Map<String, dynamic>>()
          .map(RelayDevice.fromJson)
          .toList();
    }

    List<DiscreteDevice> discretes = [];
    if (c['DiscreteDeviceList'] is List) {
      discretes = (c['DiscreteDeviceList'] as List)
          .cast<Map<String, dynamic>>()
          .map(DiscreteDevice.fromJson)
          .toList();
    }

    return ControllersPayload(relays: relays, discretes: discretes);
  }
}

class RelayWidget {
  final String id;
  final String deviceId;
  final String name;
  RelayWidget({required this.id, required this.deviceId, required this.name});

  factory RelayWidget.fromJson(Map<String, dynamic> j) =>
      RelayWidget(id: j['Id'] as String, deviceId: j['IdDevice'] as String, name: j['Name'] as String);
}

class DiscreteWidget {
  final String id;
  final String deviceId;
  final String name;
  DiscreteWidget({required this.id, required this.deviceId, required this.name});

  factory DiscreteWidget.fromJson(Map<String, dynamic> j) =>
      DiscreteWidget(id: j['Id'] as String, deviceId: j['IdDevice'] as String, name: j['Name'] as String);
}

class WidgetsPayload {
  final List<RelayWidget> relays;
  final List<DiscreteWidget> discretes;

  WidgetsPayload({required this.relays, required this.discretes});

  factory WidgetsPayload.fromJson(Map<String, dynamic> j) {
    List<RelayWidget> rel = [];
    if (j['RelayWidgetList'] is List) {
      rel = (j['RelayWidgetList'] as List)
          .cast<Map<String, dynamic>>()
          .map(RelayWidget.fromJson)
          .toList();
    }

    List<DiscreteWidget> disc = [];
    if (j['DiscreteWidgetList'] is List) {
      disc = (j['DiscreteWidgetList'] as List)
          .cast<Map<String, dynamic>>()
          .map(DiscreteWidget.fromJson)
          .toList();
    }

    return WidgetsPayload(relays: rel, discretes: disc);
  }
}

enum UiDeviceKind { relay, discrete }

class UiDeviceItem {
  final UiDeviceKind kind;
  final String deviceId;
  final String title;
  UiDeviceItem({required this.kind, required this.deviceId, required this.title});
}