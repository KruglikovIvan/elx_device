import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router.dart';
import '../../data/models/device_obx.dart';
import '../state/obx_providers.dart';
import '../ui/home_theme.dart';

class DevicesGridSection {
  static List<Widget> sliversFrom(AsyncValue<List<DeviceObx>> devices) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(HomeDims.hPad, 0, HomeDims.hPad, 0),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Устройства',
                semanticsLabel: 'Устройства',
                style: TextStyle(
                  color: HomeColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                ),
              ),
            ),
            IconButton(
              onPressed: () {/* add device */},
              icon: const Icon(Icons.add, color: HomeColors.textPrimary),
              splashRadius: 20,
            ),
          ],
        ),
      ),
    ),
    devices.when(
      data: (items) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(HomeDims.hPad, 8, HomeDims.hPad, 24),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: HomeDims.deviceTileH,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => DeviceTile(item: items[i]),
        ),
      ),
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Ошибка загрузки устройств: $e', style: const TextStyle(color: Colors.red)),
        ),
      ),
    ),
  ];
}

class DeviceTile extends ConsumerWidget {
  const DeviceTile({super.key, required this.item});
  final DeviceObx item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(devicesRepoProvider);
    final on = item.enabled;

    final bgColor = on ? HomeColors.card2 : HomeColors.card;
    final icColor = on ? HomeColors.brand : HomeColors.deviceIconInactive;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(HomeDims.radius12),
      child: InkWell(
        borderRadius: BorderRadius.circular(HomeDims.radius12),
        onTap: () {
          context.pushNamed(AppRoute.device.name, extra: DeviceNavArgs(deviceId: item.id));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    item.icon,
                    width: 26,
                    height: 26,
                    colorFilter: ColorFilter.mode(icColor, BlendMode.srcIn),
                  ),
                  const Spacer(),
                  Transform.scale(
                    scale: 0.9,
                    child: Switch.adaptive(
                      value: on,
                      activeThumbColor: HomeColors.brand,
                      activeTrackColor: HomeColors.activeTrackColor,
                      inactiveThumbColor: HomeColors.inactiveThumbColor,
                      inactiveTrackColor: HomeColors.inactiveTrackColor,
                      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.transparent;
                        }
                        return Colors.transparent;
                      }),
                      onChanged: (v) => repo.toggle(item.id, v),
                      thumbIcon: WidgetStateProperty.resolveWith((states) {
                        final selected = states.contains(WidgetState.selected);
                        return Icon(
                          Icons.circle,
                          size: 20,
                          color: selected ? HomeColors.brand : HomeColors.inactiveThumbColor,
                        );
                      }),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                item.type,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HomeColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  letterSpacing: 0,
                ),
              ),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: HomeColors.textPrimary.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}