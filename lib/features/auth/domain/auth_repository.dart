import 'package:elx_device/features/auth/domain/auth_result.dart';

abstract class AuthRepository {
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthResult> signInWithLogin({
    required String login,
    required String password,
  });
}