import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:objectbox/objectbox.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../objectbox.g.dart';
import '../../data/models/room_obx.dart';

class AppObjectBox {
  late final Store store;
  late final Box<RoomObx> rooms;
  late final Box<DeviceObx> devices;

  AppObjectBox._create(this.store) {
    rooms = Box<RoomObx>(store);
    devices = Box<DeviceObx>(store);
  }

  static Future<AppObjectBox> create() async {
    final dir = await _dbDir();
    final store = await openStore(directory: dir);
    return AppObjectBox._create(store);
  }

  static Future<String> _dbDir() async {
    if (kIsWeb) throw UnsupportedError('ObjectBox unsupported on Web');
    final appDir = await getApplicationDocumentsDirectory();
    final dir = p.join(appDir.path, 'objectbox');
    await Directory(dir).create(recursive: true);
    return dir;
  }

  Future<void> close() async => store.close();
}