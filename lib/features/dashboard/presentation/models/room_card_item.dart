import 'package:elx_device/features/dashboard/presentation/models/room.dart';

class RoomCardItem {
  final String id;
  final String title;
  final String subtitle;
  final String image;
  const RoomCardItem({required this.id, required this.title, required this.subtitle, required this.image});
}

class DemoRooms {
  static const demoRooms = [
    RoomCardItem(id:'bedroom', title:'Спальня',    subtitle:'3 устройства',  image:'assets/images/rooms/bedroom.jpg'),
    RoomCardItem(id:'bathroom',    title:'Ванная',   subtitle:'3 устройства', image:'assets/images/rooms/bathroom.jpg'),
    RoomCardItem(id:'kitchen',  title:'Кухня', subtitle:'3 устройства',  image:'assets/images/rooms/kitchen.jpg'),
  ];

  static Map<String, Room> get map => {
    for (final r in demoRooms)
      r.id : Room(id: r.id, title: r.title, subtitle: r.subtitle, image: r.image)
  };
}