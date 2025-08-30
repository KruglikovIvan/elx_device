import 'package:elx_device/features/dashboard/presentation/demo_data/demo.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/devices_grid.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/home_scaffold.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/rooms_carousel.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.userName = 'Иван'});
  final String userName;
  @override
  Widget build(BuildContext context) {
    return HomeScaffold(
      userName: userName,
      body: Expanded(
          child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child:const SizedBox(height: 24)),
                SliverToBoxAdapter(child: RoomsCarousel()),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ...DevicesGridSection.slivers(DemoDevices.demoDevices),
              ]
          )
      ),
    );
  }
}