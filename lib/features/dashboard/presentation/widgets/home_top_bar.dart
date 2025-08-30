import 'package:elx_device/features/dashboard/presentation/models/metric_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../ui/home_theme.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, required this.userName});
  final String userName;
  final List<MetricItem> metrics = const [
    MetricItem(icon: 'assets/icons/temperature_icon.svg', label: 'Температура', value: '24°C'),
    MetricItem(icon: 'assets/icons/humidity_icon.svg', label: 'Влажность', value: '30%'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: HomeColors.navBg,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(HomeDims.radius16),
          bottomRight: Radius.circular(HomeDims.radius16),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        HomeDims.hPad,
        16,
        HomeDims.hPad,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconButtonRound(
                icon: SvgPicture.asset(
                  'assets/icons/menu_icon.svg',
                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
                onTap: () {/* open drawer */},
              ),
              const Spacer(),
              _IconButtonRound(
                icon: SvgPicture.asset(
                  'assets/icons/notifications_icon.svg',
                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
                onTap: () {/* notifications */},
              ),
              const SizedBox(width: 8),
              _IconButtonRound(
                icon: SvgPicture.asset(
                  'assets/icons/filters_icon.svg',
                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
                onTap: () {/* quick settings */},
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Доброе утро,',
                      style: TextStyle(
                        color: HomeColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      userName,
                      style: const TextStyle(
                        color: HomeColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MetricChip(item: metrics[0]),
                  const SizedBox(width: 18),
                  _MetricChip(item: metrics[1]),
                ],
              )
            ],
          ),
        ],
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