import 'package:elx_device/features/dashboard/presentation/state/devices_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/room_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/screen_context.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/devices_grid.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/home_scaffold.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/rooms_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../mqtt/mqtt_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(topBarConfigProvider);

    final devicesAsync = (cfg.mode == ScreenMode.room)
        ? ref.watch(devicesByRoomIdProvider(ref.watch(currentRoomIdProvider)))
        : ref.watch(devicesAllProvider);

    ref.listen(dashboardDevicesProvider, (prev, next) {
      next.when(
        data: (items) {
          // тут можно смотреть, что реально приходит
          debugPrint('[MQTT] items: ${items.length}');
          if (items.isNotEmpty) {
            debugPrint('[MQTT] first: ${items.first}');
          }
        },
        loading: () => debugPrint('[MQTT] loading…'),
        error: (e, _) => debugPrint('[MQTT] error: $e'),
      );
    });

    return HomeScaffold(
      body: Expanded(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: const SizedBox(height: 24)),
            if (cfg.showRoomsCarousel) SliverToBoxAdapter(child: RoomsCarousel()),
            if (cfg.showRoomsCarousel) const SliverToBoxAdapter(child: SizedBox(height: 16)),
            if (cfg.mode != ScreenMode.device) ...DevicesGridSection.sliversFrom(devicesAsync),
          ],
        ),
      ),
    );
  }
}
