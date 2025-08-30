import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui/home_theme.dart';
import 'home_bottom_bar.dart';
import 'home_top_bar.dart';

class HomeScaffold extends StatelessWidget {
  const HomeScaffold({super.key, required this.body, required this.userName});

  final Widget body;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final overlay = SystemUiOverlayStyle(
      statusBarColor: HomeColors.navBg,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: HomeColors.navBg,
      systemNavigationBarIconBrightness: Brightness.light,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: HomeColors.bg,
        bottomNavigationBar: const HomeBottomBar(currentIndex: 0),
        body: SafeArea(
          child: Column(
            children: [
              HomeTopBar(userName: userName),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
