import 'package:elx_device/features/auth/presentation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/onboarding_screen.dart';

// (опционально) провайдер авторизации, чтобы потом легко добавить redirect
final authStateProvider = StreamProvider<bool>((ref) async* {
  // заглушка: неавторизован
  yield false;
});

final routerProvider = Provider<GoRouter>((ref) {
  // Когда изменится состояние авторизации, хотим пересоздать роутер:
  final _ = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: Routes.start.path,
    routes: [
      GoRoute(
        path: Routes.start.path,
        name: Routes.start.name,
        pageBuilder: (ctx, state) => const NoTransitionPage(child: LoginScreen()),
      ),
      // Добавляйте следующие экраны:
      // GoRoute(path: '/login', name: 'login', builder: (_, __) => const LoginPage()),
      // GoRoute(path: '/home', name: 'home', builder: (_, __) => const HomePage()),
    ],
    // Редирект на будущее (пример: если уже авторизован — сразу на /home)
    redirect: (ctx, state) {
      // final authed = ref.read(authStateProvider).value ?? false;
      // if (authed && state.matchedLocation == Routes.start.path) return Routes.home.path;
      return null;
    },
    errorBuilder: (ctx, state) => Scaffold(
      body: Center(
        child: Text('Routing error:\n${state.error}', textAlign: TextAlign.center),
      ),
    ),
    // Восстановление навигации системой (Android “Recents”)
    restorationScopeId: 'app_router',
    // Без лишних анимаций на первом экране
    debugLogDiagnostics: false,
  );
});

enum Routes {
  start('/');

  const Routes(this.path);
  final String path;
  String get name => toString().split('.').last;
}