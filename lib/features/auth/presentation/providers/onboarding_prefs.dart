import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kOnboardingSeen = 'onboarding_seen';

final onboardingSeenProvider = FutureProvider<bool>((ref) async {
  final sp = await SharedPreferences.getInstance();
  return sp.getBool(_kOnboardingSeen) ?? false;
});

final markOnboardingSeenProvider = Provider<Future<void> Function()>(
    (ref) => () async {
      final sp = await SharedPreferences.getInstance();
      await sp.setBool(_kOnboardingSeen, true);
    },
);