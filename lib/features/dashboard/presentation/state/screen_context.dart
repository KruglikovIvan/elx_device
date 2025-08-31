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
  });

  final ScreenMode mode;
  final String? userName;
  final String? roomTitle;
  final String? roomSubtitle;
  final String? backgroundImage;
  final bool showBack;
  final bool showBell;
  final bool showRoomsCarousel;
}

final screenModeProvider      = Provider<ScreenMode>((_) => ScreenMode.root);
final topBarConfigProvider    = Provider<TopBarConfig>((ref) {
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
    case ScreenMode.room:
      throw StateError('Room TopBarConfig must be overridden in route scope');
    case ScreenMode.security:
      throw StateError('Security TopBarConfig must be overridden in route scope');
  }
});