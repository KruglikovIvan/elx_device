import 'package:elx_device/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../ui/home_theme.dart';

class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key, required this.currentIndex});
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: HomeColors.navBg,
      padding: const EdgeInsets.only(top: 6),
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            indicatorColor: Colors.transparent,
            iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: selected ? HomeColors.brand : HomeColors.navInactive,
                size: 24,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                color: selected ? HomeColors.brand : HomeColors.navInactive,
                fontSize: 10, fontWeight: FontWeight.w400, letterSpacing: 0,
              );
            }),
            backgroundColor: Colors.transparent,
          ),
          child: NavigationBar(
            height: 76,
            backgroundColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: currentIndex,
            onDestinationSelected: (i) {
              switch (i) {
                case 0: context.goNamed(AppRoute.home.name); break;
                case 1: context.goNamed(AppRoute.stats.name); break;
                case 2: context.goNamed(AppRoute.programs.name); break;
                case 3: context.goNamed(AppRoute.settings.name); break;
              }
            },
            destinations: const [
              NavigationDestination(
                icon: ThemedSvgIcon('assets/icons/home_icon.svg'),
                label: 'Главная',
              ),
              NavigationDestination(
                icon: ThemedSvgIcon('assets/icons/stats_icon.svg'),
                label: 'Статистика',
              ),
              NavigationDestination(
                icon: ThemedSvgIcon('assets/icons/programs_icon.svg'),
                label: 'Программы',
              ),
              NavigationDestination(
                icon: ThemedSvgIcon('assets/icons/settings_icon.svg'),
                label: 'Настройки',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ThemedSvgIcon extends StatelessWidget {
  const ThemedSvgIcon(this.asset, {super.key, this.size = 26});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color;
    return SvgPicture.asset(
      asset,
      width: size, height: size,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}