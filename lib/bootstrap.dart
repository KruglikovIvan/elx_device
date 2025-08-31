import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'app/app.dart';

Future<void> bootstrap() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  // тут — DI, prefs, crashlytics (только быстрое)
  // await initDependencies();

  FlutterNativeSplash.remove();

  runApp(const ProviderScope(child: AppRoot()));
}