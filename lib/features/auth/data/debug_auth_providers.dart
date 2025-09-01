import 'package:dio/dio.dart';
import 'package:elx_device/features/auth/data/debug_auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final debugBaseUrlProvider = Provider<String>(
    (_) => const String.fromEnvironment('DEBUG_API_BASE', defaultValue: 'https://reg.mymqtt.ru'),
);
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
    headers: {'Accept': '*/*'},
    responseType: ResponseType.plain,
  ));

  if (kDebugMode) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) {
        final masked = Map.of(o.data is Map ? o.data as Map : {})
            ..update('password', (v) => '******', ifAbsent: () => null);
        debugPrint('[DEBUG-API] ${o.method} ${o.uri} data: $masked');
        h.next(o);
      },
      onResponse: (r, h) {
        debugPrint('[DEBUG-API] <== ${r.statusCode} ${r.requestOptions.uri}');
        h.next(r);
      },
      onError: (e, h) {
        debugPrint('[DEBUG-API] ERROR ${e.message}');
        h.next(e);
      },
    ));
  }
  return dio;
});

final debugAuthRepoProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(debugDioProvider);
  final pass = ref.watch(debugPassProvider);
  return DebugAuthRepository(dio, pass);
});