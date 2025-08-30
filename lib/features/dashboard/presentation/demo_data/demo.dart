import '../models/device_item.dart';
import '../models/room_card_item.dart';

class DemoRooms {
  static const demoRooms = [
    RoomCardItem(title: 'Спальня', subtitle: '3 устройства', image: 'assets/images/rooms/bedroom.jpg'),
    RoomCardItem(title: 'Ванная', subtitle: '3 устройства', image: 'assets/images/rooms/bathroom.jpg'),
    RoomCardItem(title: 'Кухня', subtitle: '3 устройства', image: 'assets/images/rooms/kitchen.jpg'),
  ];
}

class DemoDevices {
  static const demoDevices = [
    DeviceItem(title: 'Освещение', subtitle: 'Philips hue', icon: 'assets/icons/lamp_icon.svg', enabled: false),
    DeviceItem(title: 'Smart TV', subtitle: 'LG A1', icon: 'assets/icons/smart_tv_icon.svg', enabled: true),
    DeviceItem(title: 'Очиститель воздуха', subtitle: 'Xiaomi', icon: 'assets/icons/air_purifier_icon.svg', enabled: true),
    DeviceItem(title: 'Кондиционер', subtitle: 'LG 12CGH', icon: 'assets/icons/air_conditioner_icon.svg', enabled: false),
    DeviceItem(title: 'Вентилятор', subtitle: 'Mijia Smart', icon: 'assets/icons/fan_icon.svg', enabled: false),
    DeviceItem(title: 'Умный свет', subtitle: 'Яндекс лампочка', icon: 'assets/icons/lamp_icon.svg', enabled: false),
  ];
}