import 'package:dio/dio.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_result.dart';

class ProdAuthRepository implements AuthRepository {
  ProdAuthRepository(this._dio);
  final Dio _dio;

  @override
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final resp = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          validateStatus: (s) => s != null && s >= 200 && s < 500,
        ),
      );

      if ((resp.statusCode ?? 0) ~/ 100 == 2) {
        final data = resp.data as Map<String, dynamic>? ?? const{};
        final token = data['access_token'] as String?;
        return AuthResult(ok: true, token: token);
      }

      final msg = (resp.data is Map && (resp.data as Map)['message'] is String)
          ? (resp.data as Map)['message'] as String
          : 'Ошибка входа (${resp.statusCode})';
      return AuthResult(ok: false, message: msg);
    } on DioException catch (e) {
      return AuthResult(ok: false, message: 'Сеть недоступна: ${e.message}');
    } catch (e) {
      return AuthResult(ok: false, message: 'Не удалось выполнить вход');
    }
  }

  @override
  Future<AuthResult> signInWithLogin({
    required String login,
    required String password,
  }) async {
    return const AuthResult(ok: false, message: 'Not supported in prod mode');
  }
}