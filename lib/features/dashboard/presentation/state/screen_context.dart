import 'package:elx_device/features/dashboard/presentation/state/room_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ScreenMode { root, room, security }

class TopBarConfig {
  const TopBarConfig({
    required this.mode,
    this.userName,
    this.roomTitle,
    this.roomSubtitle,
    this.backgroundImage,
    this.showBack = false,
    this.showBell = true,
    this.showRoomsCarousel = true,
    this.isLoading = false,
  });

  final ScreenMode mode;
  final String? userName;
  final String? roomTitle;
  final String? roomSubtitle;
  final String? backgroundImage;
  final bool showBack;
  final bool showBell;
  final bool showRoomsCarousel;
  final bool isLoading;
}

final screenModeProvider = Provider<ScreenMode>((_) => ScreenMode.root);

final topBarConfigProvider = Provider<TopBarConfig>((ref) {
  final mode = ref.watch(screenModeProvider);
  switch (mode) {
    case ScreenMode.root:
      return const TopBarConfig(
        mode: ScreenMode.root,
        userName: 'Иван',
        showBack: false,
        showBell: true,
        showRoomsCarousel: true,
      );
    case ScreenMode.room: {
      final slug = ref.watch(currentRoomSlugProvider);
      if (slug == null) {
        return const TopBarConfig(
          mode: ScreenMode.room,
          showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true,
        );
      }
      final roomAsync = ref.watch(roomBySlugProvider(slug));
      return roomAsync.when(
        data: (room) => room == null
            ? const TopBarConfig(mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false)
            : TopBarConfig(
            mode: ScreenMode.room,
            roomTitle: room.title,
            roomSubtitle: room.subtitle,
            backgroundImage: room.image,
            showBack: true, showBell: false, showRoomsCarousel: false),
        loading: () => const TopBarConfig(mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true),
        error: (_, __) => const TopBarConfig(mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false),
      );
    }
    case ScreenMode.security:
      return const TopBarConfig(mode: ScreenMode.security, showBack: true, showBell: false, showRoomsCarousel: false);
  }
},
  dependencies: [screenModeProvider, currentRoomSlugProvider],
);