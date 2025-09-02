import 'package:elx_device/features/dashboard/data/local/objectbox_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'app/app.dart';
import 'features/dashboard/presentation/state/obx_providers.dart';

Future<void> bootstrap() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  final obx = await AppObjectBox.create();

  FlutterNativeSplash.remove();

  runApp(
    ProviderScope(
      overrides: [
        appObjectBoxProvider.overrideWithValue(obx),
      ],
      child: const AppRoot(),
    ),
  );
}