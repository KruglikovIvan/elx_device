import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'debug_auth_repository.dart';

final debugBaseUrlProvider = Provider<String>(
        (_) => const String.fromEnvironment('DEBUG_API_BASE', defaultValue: 'https://reg.mymqtt.ru',
));
final debugPassProvider = Provider<String>(
      (_) => const String.fromEnvironment('DEBUG_PASS', defaultValue: 'Gdt43hW59Hfa1S'),
);

final debugDioProvider = Provider<Dio>((ref) {
  final base = ref.watch(debugBaseUrlProvider);

  final dio = Dio(BaseOptions(
    baseUrl: base,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
    headers: {
      'Accept': 'text/html,application/json;q=0.9,*/*;q=0.8',
      'Accept-Encoding': 'gzip',
    },
    responseType: ResponseType.plain,
    validateStatus: (s) => s != null && s >= 200 && s < 500,
  ));

  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
      requestBody: true, responseBody: true, requestHeader: false,
      logPrint: (o) => debugPrint('[FF-API] $o'),
    ));
  }

  return dio;
});

final debugAuthRepoProvider = Provider<DebugAuthRepository>((ref) {
  final dio = ref.watch(debugDioProvider);
  final pass = ref.watch(debugPassProvider);
  return DebugAuthRepository(dio, pass);
});