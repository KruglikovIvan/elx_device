import 'package:elx_device/app/router.dart';
import 'package:elx_device/features/dashboard/presentation/models/metric_item.dart';
import 'package:elx_device/features/dashboard/presentation/state/devices_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/obx_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/screen_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../state/metrics_providers.dart';
import '../state/room_providers.dart';
import '../ui/home_theme.dart';

class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(topBarConfigProvider);
    final hasImage = cfg.backgroundImage != null;
    final topInset = MediaQuery.paddingOf(context).top;
    final vPadTop = topInset + HomeDims.vPad;
    final minH = topInset + (hasImage ? HomeDims.topBarWithImageH : HomeDims.topBarH);

    final deviceRepo = ref.read(devicesRepoProvider);
    final deviceId = ref.read(currentDeviceIdProvider);

    AsyncValue<RoomMetrics>? metricsAsync;
    switch (cfg.mode) {
      case ScreenMode.room:
        final roomId = ref.watch(currentRoomIdProvider);
        metricsAsync = ref.watch(roomMetricsProvider(roomId));
        break;
      case ScreenMode.root:
        metricsAsync = ref.watch(homeMetricsProvider);
        break;
      default:
        metricsAsync = null;
    }

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(HomeDims.radius16),
        bottomRight: Radius.circular(HomeDims.radius16),
      ),
      child: Container(
        constraints: BoxConstraints(minHeight: minH),
        decoration: hasImage
            ? BoxDecoration(
                color: HomeColors.navBg,
                image: DecorationImage(
                  image: AssetImage(cfg.backgroundImage!),
                  fit: BoxFit.cover,
                  opacity: 0.4,
                ),
              )
            : const BoxDecoration(color: HomeColors.navBg),
        padding: EdgeInsets.fromLTRB(HomeDims.hPad, vPadTop, HomeDims.hPad, HomeDims.vPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (cfg.showBack)
                  _IconButtonRound(
                    icon: SvgPicture.asset(
                      'assets/icons/arrow_back_icon.svg',
                      colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                    onTap: () {
                      final r = GoRouter.of(context);
                      if (r.canPop()) {
                        r.pop();
                      } else {
                        context.goNamed(AppRoute.home.name);
                      }
                    },
                  )
                else
                  _IconButtonRound(
                    icon: SvgPicture.asset(
                      'assets/icons/menu_icon.svg',
                      colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                    onTap: () {/* open drawer */},
                  ),
                const Spacer(),
                if (cfg.showBell)
                  _IconButtonRound(
                    icon: SvgPicture.asset(
                      'assets/icons/notifications_icon.svg',
                      colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                    onTap: () {/* notifications */},
                  ),
                const SizedBox(width: 8),
                if (cfg.showFilters)
                  _IconButtonRound(
                    icon: SvgPicture.asset(
                      'assets/icons/filters_icon.svg',
                      colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                    onTap: () {/* quick settings */},
                  ),
                if (cfg.showConfig)
                  _IconButtonRound(
                    icon: SvgPicture.asset(
                      'assets/icons/config_icon.svg',
                      colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                    onTap: () {/* quick settings */},
                  ),
              ],
            ),

            const SizedBox(height: 10),
            if (cfg.mode == ScreenMode.room) const SizedBox(height: 14),

            if (cfg.mode == ScreenMode.device)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (cfg.deviceTitle != null)
                          Text(cfg.deviceTitle!, style: const TextStyle(color: HomeColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w600)),
                        if (cfg.deviceSubtitle != null)
                          Text(cfg.deviceSubtitle!,
                              style: TextStyle(color: HomeColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: .95,
                    child: Switch.adaptive(
                      value: cfg.deviceEnabled ?? false,
                      activeThumbColor: HomeColors.brand,
                      activeTrackColor: HomeColors.activeTrackColor,
                      inactiveThumbColor: HomeColors.inactiveThumbColor,
                      inactiveTrackColor: HomeColors.inactiveTrackColor,
                      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                      onChanged: (v) {
                        if (deviceId != null) deviceRepo.toggle(deviceId, v);
                      },
                      thumbIcon: WidgetStateProperty.resolveWith((states) {
                        final selected = states.contains(WidgetState.selected);
                        return Icon(Icons.circle, size: 20,
                          color: selected ? HomeColors.brand : HomeColors.inactiveThumbColor,);
                      }),
                    ),
                  )
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: (cfg.mode == ScreenMode.root && cfg.userName != null)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Доброе утро,',
                                  style: TextStyle(color: HomeColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w400)),
                              Text(cfg.userName!,
                                  style: const TextStyle(color: HomeColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w600)),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (cfg.roomTitle != null)
                                Text(cfg.roomTitle!, style: const TextStyle(color: HomeColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                              if (cfg.roomSubtitle != null)
                                Text(cfg.roomSubtitle!,
                                    style: TextStyle(color: HomeColors.textPrimary.withValues(alpha: .8), fontSize: 12, fontWeight: FontWeight.w400)),
                            ],
                          ),
                  ),
                  if (metricsAsync != null)
                    metricsAsync.when(
                      data: (m) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MetricChip(item: MetricItem(
                            icon: 'assets/icons/temperature_icon.svg',
                            label: 'Температура',
                            value: (m.tempC != null) ? '${m.tempC}°C' : '—',
                          )),
                          const SizedBox(width: 18),
                          _MetricChip(item: MetricItem(
                            icon: 'assets/icons/humidity_icon.svg',
                            label: 'Влажность',
                            value: (m.humidity != null) ? '${m.humidity}%' : '—',
                          )),
                        ],
                      ),
                      loading: () => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          _MetricChip(item: MetricItem(icon: 'assets/icons/temperature_icon.svg', label: 'Температура', value: '...')),
                          SizedBox(width: 18),
                          _MetricChip(item: MetricItem(icon: 'assets/icons/humidity_icon.svg',   label: 'Влажность',   value: '...')),
                        ],
                      ),
                      error: (_, __) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          _MetricChip(item: MetricItem(icon: 'assets/icons/temperature_icon.svg', label: 'Температура', value: '—')),
                          SizedBox(width: 18),
                          _MetricChip(item: MetricItem(icon: 'assets/icons/humidity_icon.svg',   label: 'Влажность',   value: '—')),
                        ],
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _IconButtonRound extends StatelessWidget {
  const _IconButtonRound({
    required this.icon,
    required this.onTap
  });
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SizedBox(
          width: 32, height: 32,
          child: Center(child: icon),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.item});
  final MetricItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(width: 8),
        SvgPicture.asset(
          item.icon,
          width: 26, height: 26,
          colorFilter: const ColorFilter.mode(HomeColors.brand, BlendMode.srcIn),
        ),
        const SizedBox(width: 8),

        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.value,
              style: TextStyle(
                color: HomeColors.textPrimary.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0,
              ),
            ),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: HomeColors.textPrimary.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}