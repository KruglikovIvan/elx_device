import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_result.dart';

class DebugAuthRepository implements AuthRepository {
  DebugAuthRepository(this._dio, this._pass);
  final Dio _dio;
  final String _pass;

  @override
  Future<AuthResult> signInWithLogin({
    required String login,
    required String password,
  }) async {
    final form = <String, dynamic>{
      'version': '1',
      'pass': _pass,
      'query': 'getuserinfo',
      'login': login,
      'password': password,
    };

    final resp = await _dio.post(
      '/',
      data: FormData.fromMap(form),
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (s) => s != null && s >= 200 && s < 500,
      ),
    );

    final body = (resp.data ?? '').toString().toLowerCase();
    final ok =
        body.contains('"ok"') || body.contains('>ok<') || body.contains(' ok ') ||
        body.contains('success') || (resp.statusCode ?? 0) ~/ 100 == 2;

    if (!ok) {
      return AuthResult(ok: false, message: 'Неверные логин или пароль');
    }

    final token = base64Url.encode(utf8.encode('$login:$password')) as String?;

    return AuthResult(ok: true, token: token);
  }

  @override
  Future<AuthResult> signInWithEmail({required String email, required String password}) async {
    return const AuthResult(ok: false, message: 'Not supported in debug mode');
  }
}