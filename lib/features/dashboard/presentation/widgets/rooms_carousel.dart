import 'package:elx_device/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/room_obx.dart';
import '../state/room_providers.dart';
import '../ui/home_theme.dart';

class RoomsCarousel extends ConsumerWidget {
  const RoomsCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomsAllProvider);

    return SizedBox(
      height: HomeDims.roomHeight,
      child: roomsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Не удалось загрузить комнаты: $e', style: const TextStyle(color: Colors.white70)),
        ),
        data: (rooms) {
          if (rooms.isEmpty) {
            return const Center(
              child: Text('Комнат пока нет', style: TextStyle(color: Colors.white70)),
            );
          }
          return ListView.separated(
            key: const PageStorageKey('rooms_carousel'),
            physics: const BouncingScrollPhysics(),
            cacheExtent: 300,
            padding: const EdgeInsets.symmetric(horizontal: HomeDims.hPad),
            scrollDirection: Axis.horizontal,
            itemCount: rooms.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, i) => RoomCard(room: rooms[i]),
          );
        },
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room});
  final RoomObx room;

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
              extra: RoomNavArgs(roomId: room.id),
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeColors.navBg,
                  image: DecorationImage(
                    image: AssetImage(room.image),
                    fit: BoxFit.cover,
                    opacity: 0.4,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Semantics(
                    label: '${room.title}. ${room.subtitle}',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(room.title,
                            style: const TextStyle(
                              color: HomeColors.textPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              letterSpacing: 0,
                            )),
                        Text(room.subtitle,
                            style: TextStyle(
                              color: HomeColors.textPrimary.withValues(alpha: 0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0,
                            )),
                      ],
                    ),
                  )
                ),
              ),
            ],
          ),
        )
      )
    );
  }
}