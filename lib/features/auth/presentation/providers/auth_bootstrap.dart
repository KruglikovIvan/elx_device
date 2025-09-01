import 'package:elx_device/features/auth/presentation/providers/auth_providers.dart';
import 'package:elx_device/features/auth/presentation/providers/onboarding_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_state.dart';

class BootstrapState {
  const BootstrapState({required this.onboardingSeen, required this.authed});
  final bool onboardingSeen;
  final bool authed;
}

final authBootstrapProvider = FutureProvider<BootstrapState>((ref) async {
  final seen = await ref.read(onboardingSeenProvider.future);
  final session = ref.read(sessionManagerProvider);
  final token = await session.getToken();
  final authed = token != null && token.isNotEmpty;

  ref.read(authStateProvider.notifier).state = authed;
  return BootstrapState(onboardingSeen: seen, authed: authed);
});