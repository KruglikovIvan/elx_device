import 'package:elx_device/core/security/secure_credentials_store.dart';
import 'package:elx_device/features/auth/data/debug_auth_providers.dart';
import 'package:elx_device/features/auth/data/prod_auth_providers.dart';
import 'package:elx_device/features/auth/data/session_manager.dart';
import 'package:elx_device/features/auth/domain/auth_repository.dart';
import 'package:elx_device/features/auth/domain/auth_result.dart';
import 'package:elx_device/features/auth/presentation/providers/auth_mode_provider.dart';
import 'package:elx_device/features/mqtt/mqtt_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'auth_state.dart';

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
  final secureCreds = ref.watch(secureStoreProvider);
  return _SignInUsecase(repo, session, secureCreds);
});

class _SignInUsecase {
  _SignInUsecase(this._repo, this._session, this._secureCreds);
  final AuthRepository _repo;
  final SessionManager _session;
  final SecureCredentialsStore _secureCreds;

  Future<AuthResult> byEmail({required String email, required String password}) async {
    final r = await _repo.signInWithEmail(email: email, password: password);
    if (r.ok) await _session.saveAuth(authed: true, token: r.token);
    return r;
  }

  Future<AuthResult> byLogin({required String login, required String password}) async {
    final r = await _repo.signInWithLogin(login: login, password: password);
    if (r.ok) {
      await _session.saveAuth(authed: true, token: r.token);
      if (kDebugMode) {
        await _secureCreds.write(MqttCredentials(username: login, password: password));
      } else {
        await _secureCreds.clear();
      }
    }
    return r;
  }
}

final authTokenProvider = FutureProvider<String?>((ref) async {
  final session = ref.read(sessionManagerProvider);
  return session.getToken();
});

final isAuthedProvider = Provider<bool>((ref) {
  final tokenAsync = ref.watch(authTokenProvider);
  return tokenAsync.maybeWhen(data: (t) => t != null && t.isNotEmpty, orElse: () => false);
});

final signOutUsecaseProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(sessionManagerProvider).clear();
    if (kDebugMode) await ref.read(secureStoreProvider).clear();
    ref.read(authStateProvider.notifier).state = false;
  };
});

final authListenableProvider = Provider<Listenable>((ref) {
  final notifier = ValueNotifier(ref.watch(authStateProvider));
  ref.listen<bool>(authStateProvider, (_, next) {
    notifier.value = next;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});