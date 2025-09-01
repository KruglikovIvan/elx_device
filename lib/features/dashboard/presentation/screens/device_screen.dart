import 'package:elx_device/features/dashboard/data/models/device_obx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/devices_providers.dart';
import '../widgets/home_scaffold.dart';
import '../widgets/device_ac_body.dart';

class DeviceScreen extends ConsumerWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceId = ref.watch(currentDeviceIdProvider);
    if (deviceId == null) {
      return const Scaffold(body: Center(child: Text('Нет deviceId')));
    }

    final devAsync = ref.watch(deviceByIdProvider(deviceId));
    return devAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Ошибка: $e'))),
      data: (d) {
        if (d == null) return const Scaffold(body: Center(child: Text('Устройство не найдено')));

        // Выбор «плагина» по типу
        Widget body;
        switch (d.type) {
          case DeviceType.airConditioner:
            body = const AcDeviceBody(); // виджет из предыдущего шага
            break;
        // case 'Освещение':
        //   body = const LightDeviceBody();
        //   break;
          default:
            body = const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Этот тип пока не поддерживается', style: TextStyle(color: Colors.white70)),
            );
        }

        return HomeScaffold(
          // Внутри HomeScaffold уже читает topBarConfigProvider и показывает «девайсный» топбар.
          body: Expanded(child: body),
        );
      },
    );
  }
}