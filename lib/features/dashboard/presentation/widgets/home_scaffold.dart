import 'package:elx_device/features/dashboard/presentation/state/screen_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ui/home_theme.dart';
import 'home_bottom_bar.dart';
import 'home_top_bar.dart';

class HomeScaffold extends ConsumerWidget {
  const HomeScaffold({super.key, required this.body});
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(topBarConfigProvider);
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: (cfg.mode == ScreenMode.device) ? HomeColors.bg : HomeColors.navBg,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: HomeColors.bg,
        bottomNavigationBar: (cfg.mode == ScreenMode.device) ? null : const HomeBottomBar(currentIndex: 0),
        extendBody: cfg.mode == ScreenMode.device,
        body: SafeArea(
          top: false,
          bottom: true,
          child: Column(
            children: [
              Semantics(header: true, child: HomeTopBar()),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
