import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show WidgetsFlutterBinding;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../objectbox.g.dart';
import '../models/room_obx.dart';
import '../models/device_obx.dart';

class AppObjectBox {
  static AppObjectBox? _instance;

  late final Store store;
  late final Box<RoomObx> rooms;
  late final Box<DeviceObx> devices;

  AppObjectBox._(this.store)
      : rooms = Box<RoomObx>(store),
        devices = Box<DeviceObx>(store);

  static Future<AppObjectBox> create() async {
    if (_instance != null) return _instance!;
    WidgetsFlutterBinding.ensureInitialized();
    final dir = await _dbDir();
    try {
      final store = await openStore(directory: dir);
      _instance = AppObjectBox._(store);
      return _instance!;
    } on ObjectBoxException catch (e) {
      // If the database is damaged, recreate it in debug and forward it to prod.
      if (kDebugMode) {
        try {
          await Directory(dir).delete(recursive: true);
          final store = await openStore(directory: dir);
          _instance = AppObjectBox._(store);
          return _instance!;
        } catch (_) {
          rethrow;
        }
      } else {
        rethrow;
      }
    }
  }


  static Future<String> _dbDir() async {
    if (kIsWeb) {
      throw UnsupportedError('ObjectBox is not supported on Web');
    }
    final supportDir = await getApplicationSupportDirectory();
    final dir = p.join(supportDir.path, 'objectbox');
    await Directory(dir).create(recursive: true);
    return dir;
  }

  Future<void> close() async {
    store.awaitQueueCompletion();
    store.close();
    _instance = null;
  }
}