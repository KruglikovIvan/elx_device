import 'package:elx_device/features/dashboard/presentation/state/devices_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/room_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ScreenMode { root, room, security, device }

class TopBarConfig {
  const TopBarConfig({
    required this.mode,
    this.userName,
    this.roomTitle,
    this.roomSubtitle,
    this.backgroundImage,
    this.deviceTitle,
    this.deviceSubtitle,
    this.deviceEnabled,
    this.showBack = false,
    this.showBell = true,
    this.showConfig = false,
    this.showFilters = true,
    this.showRoomsCarousel = true,
    this.isLoading = false,
  });

  final ScreenMode mode;

  final String? userName;
  final String? roomTitle;
  final String? roomSubtitle;
  final String? backgroundImage;

  final String? deviceTitle;
  final String? deviceSubtitle;
  final bool? deviceEnabled;

  final bool showBack;
  final bool showBell;
  final bool showConfig;
  final bool showFilters;
  final bool showRoomsCarousel;
  final bool isLoading;
}

final screenModeProvider = Provider<ScreenMode>((_) => ScreenMode.root);

final topBarConfigProvider = Provider<TopBarConfig>((ref) {
  final mode = ref.watch(screenModeProvider);

  switch (mode) {
    // -------------------- ROOT --------------------
    case ScreenMode.root:
      return const TopBarConfig(
        mode: ScreenMode.root,
        userName: 'Иван',
        showBack: false,
        showBell: true,
        showRoomsCarousel: true,
      );

    // -------------------- ROOM --------------------
    case ScreenMode.room: {
      final roomId = ref.watch(currentRoomIdProvider);
      final roomAsync = ref.watch(roomByIdProvider(roomId));

      return roomAsync.when(
        data: (room) => room == null
            ? const TopBarConfig(
                mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false)
            : TopBarConfig(
                mode: ScreenMode.room,
                roomTitle: room.title,
                roomSubtitle: room.subtitle,
                backgroundImage: room.image,
                showBack: true,
                showBell: false,
                showRoomsCarousel: false,
              ),
        loading: () => const TopBarConfig(
            mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true),
        error: (_, __) => const TopBarConfig(
            mode: ScreenMode.room, showBack: true, showBell: false, showRoomsCarousel: false),
      );
    }

    // -------------------- DEVICE --------------------
    case ScreenMode.device: {
      final deviceId = ref.watch(currentDeviceIdProvider);
      if (deviceId == null) {
        return const TopBarConfig(
            mode: ScreenMode.device, showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true);
      }

      final devAsync = ref.watch(deviceByIdProvider(deviceId));
      return devAsync.when(
        data: (d) {
          if (d == null) {
            return const TopBarConfig(
                mode: ScreenMode.device, showBack: true, showBell: false, showRoomsCarousel: false);
          }

          final roomId = d.room.targetId;
          if (roomId == null || roomId == 0) {
            return TopBarConfig(
              mode: ScreenMode.device,
              deviceTitle: d.name,
              deviceSubtitle: null,
              deviceEnabled: d.enabled,
              showBack: true,
              showBell: false,
              showFilters: false,
              showConfig: true,
              showRoomsCarousel: false,
            );
          }

          final roomAsync = ref.watch(roomByIdProvider(roomId));
          return roomAsync.when(
            data: (room) => TopBarConfig(
              mode: ScreenMode.device,
              deviceTitle: d.name,
              deviceSubtitle: room?.title ?? '',
              deviceEnabled: d.enabled,
              showBack: true,
              showBell: false,
              showFilters: false,
              showConfig: true,
              showRoomsCarousel: false,
            ),
            loading: () => TopBarConfig(
              mode: ScreenMode.device,
              deviceTitle: d.name,
              deviceSubtitle: null,
              deviceEnabled: d.enabled,
              showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true,
            ),
            error: (_, __) => TopBarConfig(
              mode: ScreenMode.device,
              deviceTitle: d.name,
              deviceSubtitle: null,
              deviceEnabled: d.enabled,
              showBack: true, showBell: false, showRoomsCarousel: false,
            ),
          );
        },
        loading: () => const TopBarConfig(
            mode: ScreenMode.device, showBack: true, showBell: false, showRoomsCarousel: false, isLoading: true),
        error: (_, __) => const TopBarConfig(
            mode: ScreenMode.device, showBack: true, showBell: false, showRoomsCarousel: false),
      );
    }

    // -------------------- SECURITY --------------------
    case ScreenMode.security:
      return const TopBarConfig(
          mode: ScreenMode.security, showBack: true, showBell: false, showRoomsCarousel: false);
  }
},
  dependencies: [screenModeProvider, currentRoomIdProvider, currentDeviceIdProvider],
);