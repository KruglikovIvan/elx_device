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

final authStateProvider = StateProvider<bool>((_) => true);

enum AppRoute {
  onboarding('/onboarding'),
  login('/login'),
  signup('/signup'),
  recoverPassword('/recover-password'),
  verifyCode('/verify-code'),
  changePassword('/change-password'),
  home('/home'),
  room('/room');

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

final routerProvider = Provider<GoRouter>((ref) {
  ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoute.onboarding.path,
    restorationScopeId: 'app_router',
    debugLogDiagnostics: false,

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
          final args = state.extra as RoomTopBarArgs;
          return NoTransitionPage(
            child: ProviderScope(
              overrides: [
                screenModeProvider.overrideWithValue(ScreenMode.room),
                topBarConfigProvider.overrideWithValue(
                  TopBarConfig(
                    mode: ScreenMode.room,
                    roomTitle: args.title,
                    roomSubtitle: args.subtitle,
                    backgroundImage: args.backgroundImage,
                    showBack: true,
                    showBell: false,
                    showRoomsCarousel: false,
                  ),
                ),
              ],
              child: const HomeScreen(),
            ),
          );
        },
      ),
    ],

    redirect: (ctx, state) {
      final authed = ref.read(authStateProvider);
      final loggingIn = state.matchedLocation == AppRoute.login.path ||
                        state.matchedLocation == AppRoute.signup.path ||
                        state.matchedLocation == AppRoute.recoverPassword.path;

      if (!authed && state.matchedLocation == AppRoute.home.path) {
        if (state.matchedLocation == AppRoute.login.path) return null;
        return AppRoute.login.path;
      }

      if (authed && (loggingIn || state.matchedLocation == AppRoute.onboarding.path)) {
        return AppRoute.home.path;
      }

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