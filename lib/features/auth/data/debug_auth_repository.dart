import 'package:dio/dio.dart';

class DebugAuthRepository {
  DebugAuthRepository(this._dio, this._pass);
  final Dio _dio;
  final String _pass;

  Future<bool> signIn({required String login, required String password}) async {
    final form = <String, dynamic>{
      'version': '1',
      'pass': _pass,
      'query': 'getuserinfo',
      'login': login,
      'password': password,
    };

    final resp = await _dio.post(
      '/',
      data: form,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        responseType: ResponseType.plain,
      ),
    );

    final body = (resp.data ?? '').toString();

    final lower = body.toLowerCase();
    if (lower.contains('"ok"') ||
        lower.contains('>ok<') ||
        lower.contains('ok') ||
        lower.contains('success')) {
      return true;
    }

    if (lower.contains('error') || lower.contains('wrong') || lower.contains('fail')) {
      return false;
    }

    return resp.statusCode != null && resp.statusCode! >= 200 && resp.statusCode! < 300;
  }
}