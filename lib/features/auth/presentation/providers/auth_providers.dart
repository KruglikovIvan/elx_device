import 'package:elx_device/app/router.dart';
import 'package:elx_device/features/auth/data/debug_auth_providers.dart';
import 'package:elx_device/features/auth/data/prod_auth_providers.dart';
import 'package:elx_device/features/auth/data/session_manager.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_result.dart';
import 'package:elx_device/features/auth/presentation/providers/auth_mode_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final sessionManagerProvider = Provider<SessionManager>((_) {
  const storage = FlutterSecureStorage();
  return SessionManager(storage);
});

final signInUsecaseProvider = Provider<_SignInUsecase>((ref) {
  final mode = ref.watch(authModeProvider);
  final repo = switch (mode) {
    AuthMode.email => ref.watch(prodAuthRepoProvider),
    AuthMode.login => ref.watch(debugAuthRepoProvider),
  };
  final session = ref.watch(sessionManagerProvider);
  return _SignInUsecase(repo, session);
});

class _SignInUsecase {
  _SignInUsecase(this._repo, this._session);
  final AuthRepository _repo;
  final SessionManager _session;

  Future<AuthResult> byEmail({required String email, required String password}) async {
    final r = await _repo.signInWithEmail(email: email, password: password);
    if (r.ok) await _session.saveAuth(authed: true, token: r.token);
    return r;
  }

  Future<AuthResult> byLogin({required String login, required String password}) async {
    final r = await _repo.signInWithLogin(login: login, password: password);
    if (r.ok) await _session.saveAuth(authed: true, token: r.token);
    return r;
  }
}

final authTokenProvider = FutureProvider<String?>((ref) async {
  final session = ref.read(sessionManagerProvider);
  return session.getToken();
});

final signOutUsecaseProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final session = ref.read(sessionManagerProvider);
    await session.clear();
    ref.read(authStateProvider.notifier).state = false;
  };
});