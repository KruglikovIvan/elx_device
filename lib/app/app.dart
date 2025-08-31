import 'package:elx_device/features/dashboard/presentation/state/obx_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'router.dart';

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(objectBoxProvider);
    ref.watch(seedProvider);

    final GoRouter router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ELX-DEVICE',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      routerConfig: router,
      restorationScopeId: 'app',
    );
  }
}