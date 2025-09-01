import 'package:dio/dio.dart';
import 'package:elx_device/features/auth/data/prod_auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final prodBaseUrlProvider = Provider<String>(
    (_) => const String.fromEnvironment('API_BASE', defaultValue: 'https://api.domain.ru'),
);

final prodDioProvider = Provider<Dio>((ref) {
  final base = ref.watch(prodBaseUrlProvider);
  return Dio(BaseOptions(
    baseUrl: base,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
    headers: {'Accept': 'application/json'},
    responseType: ResponseType.json,
  ));
});

final prodAuthRepoProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(prodDioProvider);
  return ProdAuthRepository(dio);
});