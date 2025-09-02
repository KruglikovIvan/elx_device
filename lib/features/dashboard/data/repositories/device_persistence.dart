import 'package:elx_device/objectbox.g.dart';
import 'package:objectbox/objectbox.dart';
import 'package:elx_device/features/dashboard/data/models/device_obx.dart';

class DevicePersistence {
  DevicePersistence(this.store);
  final Store store;

  /// Batch upsert (idempotent).
  Future<void> upsertAll(List<DeviceObx> devices) async {
    if (devices.isEmpty) return;
    final box = store.box<DeviceObx>();
    await box.putManyAsync(devices, mode: PutMode.put); // insertOrReplace
  }

  /// Remove everything that is not in keepIds - efficiently, without loading all entities into memory.
  Future<int> deleteAllExcept(Set<int> keepIds) async {
    final box = store.box<DeviceObx>();

    if (keepIds.isEmpty) {
      return 0;
    }

    final q = box.query(DeviceObx_.id.notOneOf(keepIds.toList())).build();
    try {
      // remove() is performed on the native side - quickly and without object allocations.
      final removed = q.remove();
      return removed;
    } finally {
      q.close();
    }
  }
}