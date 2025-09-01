import 'package:elx_device/features/auth/presentation/providers/auth_bootstrap.dart';
import 'package:elx_device/features/auth/presentation/providers/auth_providers.dart';
import 'package:elx_device/features/auth/presentation/providers/auth_state.dart';
import 'package:elx_device/features/dashboard/presentation/dashboard_screen.dart';
import 'package:elx_device/features/dashboard/presentation/state/screen_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:elx_device/features/auth/presentation/onboarding_screen.dart';
import 'package:elx_device/features/auth/presentation/login_screen.dart';
import 'package:elx_device/features/auth/presentation/signup_screen.dart';
import 'package:elx_device/features/auth/presentation/recover_password_screen.dart';
import 'package:elx_device/features/auth/presentation/verify_code_screen.dart';
import 'package:elx_device/features/auth/presentation/change_password_screen.dart';

import '../features/dashboard/presentation/screens/device_screen.dart';
import '../features/dashboard/presentation/state/devices_providers.dart';
import '../features/dashboard/presentation/state/room_providers.dart';

enum AppRoute {
  onboarding('/onboarding'),
  login('/login'),
  signup('/signup'),
  recoverPassword('/recover-password'),
  verifyCode('/verify-code'),
  changePassword('/change-password'),
  home('/home'),
  room('/room'),
  device('/device'),
  stats('/stats'),
  programs('/programs'),
  settings('/settings');

  const AppRoute(this.path);
  final String path;
  String get name => toString().split('.').last;
}

class RoomTopBarArgs {
  const RoomTopBarArgs({
    required this.backgroundImage,
    required this.title,
    required this.subtitle,
  });
  final String backgroundImage;
  final String title;
  final String subtitle;
}

class RoomNavArgs {
  const RoomNavArgs({required this.roomId});
  final int roomId;
}

class DeviceNavArgs {
  const DeviceNavArgs({required this.deviceId});
  final int deviceId;
}

final routerProvider = Provider<GoRouter>((ref) {
  final bootstrapAsync = ref.watch(authBootstrapProvider);
  final authListenable = ref.watch(authListenableProvider);
  final authedMem = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoute.onboarding.path,
    restorationScopeId: 'app_router',
    debugLogDiagnostics: false,
    refreshListenable: authListenable,

    routes: [
      GoRoute(
        path: AppRoute.onboarding.path,
        name: AppRoute.onboarding.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoute.signup.path,
        name: AppRoute.signup.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: SignUpScreen()),
      ),
      GoRoute(
        path: AppRoute.recoverPassword.path,
        name: AppRoute.recoverPassword.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: RecoverPasswordScreen()),
      ),
      GoRoute(
        path: AppRoute.verifyCode.path,
        name: AppRoute.verifyCode.name,
        pageBuilder: (ctx, state) {
          final email = state.extra is String ? state.extra as String : null;
          return NoTransitionPage(
            child: VerifyCodeScreen(email: email),
          );
        },
      ),
      GoRoute(
        path: AppRoute.changePassword.path,
        name: AppRoute.changePassword.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: ChangePasswordScreen()),
      ),
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: HomeScreen()),
      ),
      GoRoute(
        path: AppRoute.room.path,
        name: AppRoute.room.name,
        pageBuilder: (ctx, state) {
          final args = state.extra as RoomNavArgs;
          return NoTransitionPage(
            child: ProviderScope(
              overrides: [
                screenModeProvider.overrideWithValue(ScreenMode.room),
                currentRoomIdProvider.overrideWithValue(args.roomId),
              ],
              child: const HomeScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoute.device.path,
        name: AppRoute.device.name,
        pageBuilder: (ctx, state) {
          final args = state.extra as DeviceNavArgs;
          return NoTransitionPage(
            child: ProviderScope(
              overrides: [
                screenModeProvider.overrideWithValue(ScreenMode.device),
                currentDeviceIdProvider.overrideWithValue(args.deviceId),
              ],
              child: const DeviceScreen(),
            ),
          );
        },
      ),
    ],

    redirect: (ctx, state) {
      if (bootstrapAsync.isLoading || !bootstrapAsync.hasValue) return null;
      final b = bootstrapAsync.value!;
      final effectiveAuthed = b.authed || authedMem;

      final location = state.matchedLocation;
      final isOnboarding = location == AppRoute.onboarding.path;
      final isLoginFlow = location == AppRoute.login.path ||
                          location == AppRoute.signup.path ||
                          location == AppRoute.recoverPassword.path ||
                          location == AppRoute.verifyCode.path ||
                          location == AppRoute.changePassword.path;

      if (!b.onboardingSeen && !isOnboarding) return AppRoute.onboarding.path;
      if (b.onboardingSeen && isOnboarding) return effectiveAuthed ? AppRoute.home.path : AppRoute.login.path;
      if (!effectiveAuthed && location == AppRoute.home.path) return AppRoute.login.path;
      if (effectiveAuthed && isLoginFlow) return AppRoute.home.path;

      return null;
    },

    errorBuilder: (ctx, state) => Scaffold(
      body: Center(
        child: Text(
          'Routing error:\n${state.error}',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
});