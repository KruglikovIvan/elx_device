import 'package:elx_device/app/router.dart';
import 'package:elx_device/features/dashboard/presentation/demo_data/demo.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/room_card_item.dart';
import '../ui/home_theme.dart';

class RoomsCarousel extends StatelessWidget {
  const RoomsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: HomeDims.roomHeight,
      child: ListView.separated(
        key: const PageStorageKey('rooms_carousel'),
        physics: const BouncingScrollPhysics(),
        cacheExtent: 300,
        padding: const EdgeInsets.symmetric(horizontal: HomeDims.hPad),
        scrollDirection: Axis.horizontal,
        itemCount: DemoRooms.demoRooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, i) => RoomCard(item: DemoRooms.demoRooms[i]),
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.item});
  final RoomCardItem item;

  @override
  Widget build(BuildContext context) {
    final cardW = (MediaQuery.sizeOf(context).width * 0.82).clamp(280.0, 420.0);
    return SizedBox(
      width: cardW,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(HomeDims.radius16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            context.pushNamed(
              AppRoute.room.name,
              extra: RoomTopBarArgs(
                backgroundImage: item.image,
                title: item.title,
                subtitle: item.subtitle,
                // при желании можно сразу передать title/subtitle для топбара:
                // title: item.title, subtitle: item.subtitle,
              ),
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // фон-изображение
              DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeColors.navBg,
                  image: DecorationImage(
                    image: AssetImage(item.image),
                    fit: BoxFit.cover,
                    opacity: 0.4,
                  ),
                ),
              ),
              // подписи
              Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title,
                          style: const TextStyle(
                            color: HomeColors.textPrimary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            letterSpacing: 0,
                          )),
                      Text(item.subtitle,
                          style: TextStyle(
                            color: HomeColors.textPrimary.withValues(alpha: 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )
      )
    );
  }
}